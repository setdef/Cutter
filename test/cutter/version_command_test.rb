# frozen_string_literal: true

require "test_helper"
require "support/billing_repository"
require "support/version_test_case"

class VersionCommandTest < VersionTestCase
  def test_names_the_version_a_trunk_commit_would_release_as
    run_with(TRUNK)

    assert_equal [0, "commit=#{SHA}\nversion=0.4.0\ntag=v0.4.0\nversions={\"\":\"0.4.0\"}\n"], [status, outputs]
  end

  def test_says_in_the_summary_which_version_to_build_with
    run_with(TRUNK)

    assert_equal "Build 4f2a9c1 with the version 0.4.0: it would release as v0.4.0.\n", summary
  end

  def test_records_the_inputs_cutters_commit_and_the_commit
    run_with(TRUNK.merge("CUTTER_CHANGELOG" => "docs/CHANGELOG.md"))

    assert_equal({ "cutter" => PIN, "changelog" => "docs/CHANGELOG.md", "packages" => "", "commit" => SHA,
                   "tags" => [] }, record)
  end

  def test_records_the_tag_it_names
    run_with(TRUNK)

    assert_equal ["v0.4.0"], tags
  end

  def test_names_a_tags_version_and_asks_github_only_for_the_settings_file
    run_with

    assert_equal ["commit=#{SHA}\nversion=0.4.0\ntag=v0.4.0\nversions={\"\":\"0.4.0\"}\n", [:file], ["v0.4.0"]],
                 [outputs, github.requests, tags]
  end

  def test_names_no_version_for_a_tag_that_names_none
    run_with("GITHUB_REF_NAME" => "v0.4")

    assert_equal ["commit=\nversion=\ntag=\nversions={}\n", []], [outputs, tags]
  end

  def test_names_each_packages_tag_and_its_version_by_tag_prefix
    run_for_packages

    assert_equal ["commit=\nversion=\ntag=\nversions={\"invoice/\":\"0.4.0\",\"receipt/\":\"1.3.0\"}\n",
                  %w[invoice/v0.4.0 receipt/v1.3.0]], [outputs, tags]
  end

  def test_names_a_package_tags_version_by_its_tag_prefix
    run_with("GITHUB_REF_NAME" => "invoice/v0.4.0", "CUTTER_PACKAGES" => BillingRepository::PACKAGES)

    assert_equal "commit=#{SHA}\nversion=0.4.0\ntag=invoice/v0.4.0\nversions={\"invoice/\":\"0.4.0\"}\n", outputs
  end

  def test_says_in_the_summary_what_each_package_would_release_as
    run_for_packages

    assert_equal "4f2a9c1 would release as invoice/v0.4.0.\n4f2a9c1 would release as receipt/v1.3.0.\n", summary
  end

  private

  def run_for_packages
    @github = FakeGitHub.new(**BillingRepository::HELD)
    run_with(TRUNK.merge("CUTTER_PACKAGES" => BillingRepository::PACKAGES))
  end
end
