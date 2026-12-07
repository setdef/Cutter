# frozen_string_literal: true

require "test_helper"
require "support/later_commit"
require "support/tokenless_github"
require "support/version_test_case"
require "cutter/github/error"

class VersionCommandQuietTest < VersionTestCase
  UNNAMED = "commit=\nversion=\ntag=\nversions={}\n"
  LOST = "the build carries no new version, and this run releases none"

  class Failing < FakeGitHub
    def tags = raise Cutter::GitHub::Error, "GitHub answered 500 to GET /repos/acme/invoice/tags"
  end

  def test_names_no_version_for_a_changelog_that_lists_nothing_new
    @github = FakeGitHub.new(**LaterCommit.invoice(InvoiceChangelog::TAGGED))
    run_with(LaterCommit::TRUNK)

    assert_equal [UNNAMED, [], "5b0c1d2 would release no new version: build it with the version it has.\n"],
                 [outputs, tags, summary]
  end

  def test_names_nothing_for_a_branch_cutter_previews_nothing_on
    run_with(TRUNK.merge("GITHUB_REF_NAME" => "bisect/4f2a9c1"))

    assert_equal [0, UNNAMED, [:file], []], [status, outputs, github.requests, tags]
  end

  def test_warns_and_names_nothing_when_github_fails
    @github = Failing.new(**InvoiceRepository::HELD)
    run_with(TRUNK)
    message = "GitHub answered 500 to GET /repos/acme/invoice/tags; #{LOST}"

    assert_equal [0, UNNAMED, [], "::warning::#{message}\n", "#{message}\n"],
                 [status, outputs, tags, annotations, summary]
  end

  def test_warns_and_names_nothing_without_a_token
    @github = TokenlessGitHub.new(**InvoiceRepository::HELD)
    run_with(TRUNK)

    assert_equal [UNNAMED, [], "::warning::the version step got no GitHub token on standard input; #{LOST}\n"],
                 [outputs, github.requests, annotations]
  end

  def test_stops_and_records_nothing_for_an_event_it_doesnt_look_at
    run_with("GITHUB_EVENT_NAME" => "pull_request")

    assert_equal [1, "::error::this workflow runs for a branch or a tag, not for pull_request\n", nil],
                 [status, annotations, record]
  end
end
