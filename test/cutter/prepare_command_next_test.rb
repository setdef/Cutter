# frozen_string_literal: true

require "test_helper"
require "support/prepare_after_test_case"

class PrepareCommandNextTest < PrepareAfterTestCase
  def test_releases_what_came_after_a_release_and_nothing_that_was_in_it
    after(InvoiceChangelog::RECORDED.sub("## [Unreleased]\n", "## [Unreleased]\n\n### Fixed\n\n- Another crash.\n"))
    prepare

    assert_equal "0.4.1", outputs.fetch("version")
    assert_match(/\A## \[Unreleased\]\n\n## \[0\.4\.1\][^\n]*\n\n### Fixed\n\n- Another crash\.\n\n## \[0\.4\.0\]/,
                 made.files.fetch("CHANGELOG.md"))
  end

  def test_releases_nothing_when_nothing_came_after_a_release
    after(InvoiceChangelog::RECORDED)
    prepare

    assert_left_alone("lists nothing new since v0.4.0")
    assert_empty tracker.changes
  end

  def test_releases_the_revert_of_a_change_that_is_out_already
    entry = "## [Unreleased]\n\n### Fixed\n\n- `invoice total` keeps every digit again.\n"
    after(InvoiceChangelog::RECORDED.sub("## [Unreleased]\n", entry),
          messages: { TIP => "revert: x\n\nThis reverts commit #{RELEASED}." })
    prepare

    assert_equal "0.4.1", outputs.fetch("version")
  end

  def test_takes_a_revert_of_a_released_commit_for_no_version_taken_back
    after(InvoiceChangelog::RECORDED, messages: { TIP => "revert: x\n\nThis reverts commit #{OUT}." })
    prepare

    refute_includes summary, "Cutter took v0.4.0 back"
  end
end
