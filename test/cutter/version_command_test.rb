# frozen_string_literal: true

require "test_helper"
require "json"
require "stringio"
require "tmpdir"
require "support/billing_repository"
require "support/fake_github"
require "support/invoice_repository"
require "support/later_commit"
require "support/tokenless_github"
require "cutter/github/error"
require "cutter/version_command"

class VersionCommandTest < Minitest::Test
  SHA = StepEnvironment::SHA
  TRUNK = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze

  # A FakeGitHub whose list of tags GitHub answers with a 500.
  class Failing < FakeGitHub
    def tags = raise Cutter::GitHub::Error, "GitHub answered 500 to GET /repos/acme/invoice/tags"
  end

  def setup
    @github = FakeGitHub.new(**InvoiceRepository::HELD)
    @out = StringIO.new
  end

  def test_names_the_version_a_trunk_commit_would_release_as
    run_with(TRUNK)

    assert_equal [0, "commit=#{SHA}\nversion=0.4.0\ntag=v0.4.0\n"], [@status, @outputs]
  end

  def test_says_in_the_summary_which_version_to_build_with
    run_with(TRUNK)

    assert_equal "Build 4f2a9c1 with the version 0.4.0: it would release as v0.4.0.\n", @summary
  end

  def test_records_the_inputs_cutters_commit_and_the_commit
    run_with(TRUNK.merge("CUTTER_CHANGELOG" => "docs/CHANGELOG.md"))

    assert_equal({ "cutter" => "c0ffee0#{'0' * 33}", "changelog" => "docs/CHANGELOG.md", "packages" => "",
                   "commit" => SHA, "tags" => [] }, @record)
  end

  def test_records_the_tag_it_names
    run_with(TRUNK)

    assert_equal ["v0.4.0"], @record.fetch("tags")
  end

  def test_names_a_tags_version_and_asks_github_nothing
    run_with

    assert_equal ["commit=#{SHA}\nversion=0.4.0\ntag=v0.4.0\n", [], ["v0.4.0"]],
                 [@outputs, @github.requests, @record.fetch("tags")]
  end

  def test_names_no_version_for_a_tag_that_names_none
    run_with("GITHUB_REF_NAME" => "v0.4")

    assert_equal ["commit=\nversion=\ntag=\n", []], [@outputs, @record.fetch("tags")]
  end

  def test_names_no_version_for_a_changelog_that_lists_nothing_new
    @github = FakeGitHub.new(**LaterCommit.invoice(InvoiceChangelog::TAGGED))
    run_with(LaterCommit::TRUNK)

    assert_equal ["commit=\nversion=\ntag=\n", []], [@outputs, @record.fetch("tags")]
  end

  def test_says_that_a_commit_that_releases_nothing_keeps_its_version
    @github = FakeGitHub.new(**LaterCommit.invoice(InvoiceChangelog::TAGGED))
    run_with(LaterCommit::TRUNK)

    assert_equal "5b0c1d2 would release no new version: build it with the version it has.\n", @summary
  end

  def test_names_each_packages_tag_and_no_version_in_the_outputs
    @github = FakeGitHub.new(**BillingRepository::HELD)
    run_with(TRUNK.merge("CUTTER_PACKAGES" => BillingRepository::PACKAGES))

    assert_equal ["commit=\nversion=\ntag=\n", %w[invoice/v0.4.0 receipt/v1.3.0]], [@outputs, @record.fetch("tags")]
  end

  def test_names_nothing_for_a_branch_cutter_previews_nothing_on
    run_with(TRUNK.merge("GITHUB_REF_NAME" => "bisect/4f2a9c1"))

    assert_equal [0, "commit=\nversion=\ntag=\n", [], []], [@status, @outputs, @github.requests, @record.fetch("tags")]
  end

  def test_warns_and_names_nothing_when_github_fails
    @github = Failing.new(**InvoiceRepository::HELD)
    run_with(TRUNK)

    assert_equal [0, "commit=\nversion=\ntag=\n", []], [@status, @outputs, @record.fetch("tags")]
    assert_equal "::warning::GitHub answered 500 to GET /repos/acme/invoice/tags; " \
                 "the build carries no new version, and this run releases none\n", @out.string
  end

  def test_says_in_the_summary_why_it_names_nothing_when_github_fails
    @github = Failing.new(**InvoiceRepository::HELD)
    run_with(TRUNK)

    assert_equal "GitHub answered 500 to GET /repos/acme/invoice/tags; " \
                 "the build carries no new version, and this run releases none\n", @summary
  end

  def test_warns_and_names_nothing_without_a_token
    @github = TokenlessGitHub.new(**InvoiceRepository::HELD)
    run_with(TRUNK)

    assert_equal ["commit=\nversion=\ntag=\n", [], "::warning::the version step got no GitHub token on standard " \
                                                   "input; the build carries no new version, and this run releases " \
                                                   "none\n"], [@outputs, @github.requests, @out.string]
  end

  def test_stops_for_an_event_it_doesnt_look_at
    run_with("GITHUB_EVENT_NAME" => "pull_request")

    assert_equal [1, "::error::this workflow runs for a branch or a tag, not for pull_request\n"],
                 [@status, @out.string]
  end

  private

  def run_with(overrides = {})
    Dir.mktmpdir do |folder|
      record = File.join(folder, "cutter-version", "version.json")
      variables = { "CUTTER_VERSION_RECORD" => record, "CUTTER_WORKFLOW_SHA" => "c0ffee0#{'0' * 33}", **overrides }
      StepEnvironment.open(variables) do |env|
        @status = Cutter::VersionCommand.new(env, @out).run(@github)
        @outputs = File.read(env.fetch("GITHUB_OUTPUT"))
        @summary = File.read(env.fetch("GITHUB_STEP_SUMMARY"))
      end
      @record = JSON.parse(File.read(record)) if File.exist?(record)
    end
  end
end
