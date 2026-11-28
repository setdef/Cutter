# frozen_string_literal: true

require "test_helper"
require "support/record_step_test_case"

class RecordStepTest < RecordStepTestCase
  def test_pushes_one_commit_to_trunk
    assert_equal [0, ["chore: record v0.4.0 in the changelog"]], [record, pushed.map(&:message)]
  end

  def test_dates_the_tagged_commits_entries_in_trunks_changelog
    record

    assert pushed_file("CHANGELOG.md").start_with?("## [Unreleased]\n\n## [0.4.0] - 2026-11-27\n\n### Added\n")
  end

  def test_links_the_release_at_the_foot_of_the_changelog
    record

    assert pushed_file("CHANGELOG.md").end_with?(
      "[Unreleased]: https://github.com/acme/invoice/compare/v0.4.0...HEAD\n" \
      "[0.4.0]: https://github.com/acme/invoice/releases/tag/v0.4.0\n"
    )
  end

  def test_says_which_commit_it_recorded_in
    record

    assert_equal "Recorded v0.4.0 on trunk in #{checkout.tip}, and started ci.yml there.\n", summary
  end
end
