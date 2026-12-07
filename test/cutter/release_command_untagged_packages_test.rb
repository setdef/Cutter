# frozen_string_literal: true

require "test_helper"
require "support/releases_output"
require "support/untagged_packages_test_case"

class ReleaseCommandUntaggedPackagesTest < UntaggedPackagesTestCase
  def test_tags_and_publishes_each_package_that_calls_for_a_version
    run_packages

    assert_equal [TAGS, TAGS], [github.created.map(&:tag), github.published.map(&:tag)]
  end

  def test_publishes_each_package_with_the_files_under_its_tag_prefix
    run_packages
    files = github.published.map { it.assets.keys - ["SHA256SUMS"] }

    assert_equal [["invoice-0.4.0.gem"], ["receipt-1.3.0.gem"]], files
  end

  def test_names_each_release_in_the_releases_output_and_hands_each_to_the_record_step
    run_packages

    assert_equal "published=true\nrecord=true\n#{ReleasesOutput.line(*TAGS)}record-tag=#{TAGS.join(' ')}\n" \
                 "record-commit=#{SHA}\n", outputs.lines.last(5).join
  end

  def test_leaves_out_a_package_whose_changelog_lists_nothing_new
    hold(BillingRepository::HELD.fetch(:files).merge([BillingRepository::RECEIPT, SHA] => "## [Unreleased]\n"))
    run_packages

    assert_equal ["invoice/v0.4.0"], github.published.map(&:tag)
  end
end
