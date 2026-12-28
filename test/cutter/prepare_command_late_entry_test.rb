# frozen_string_literal: true

require "test_helper"
require "support/prepare_after_test_case"

class PrepareCommandLateEntryTest < PrepareAfterTestCase
  LATE = "- `invoice void` no longer fails on an invoice with no lines.\n"

  def test_releases_a_change_whose_entry_landed_under_the_heading_of_a_release
    after(InvoiceChangelog::RECORDED.sub(LATE, "#{LATE}- `invoice send` retries.\n"),
          ["lib/invoice.rb", "CHANGELOG.md"])
    prepare

    assert_equal "0.4.1", outputs.fetch("version")
  end

  def test_files_an_issue_for_an_entry_there_that_no_change_of_code_came_with
    after(InvoiceChangelog::RECORDED.sub(LATE, "#{LATE}- `invoice send` retries.\n"), ["CHANGELOG.md"])
    prepare

    assert_left_alone("lists nothing new since v0.4.0")
    assert_equal ["An entry is under ## [0.4.0] in `CHANGELOG.md`, and that release doesn't have it"],
                 tracker.changes.map(&:title)
  end

  def test_releases_nothing_for_a_released_entry_that_a_commit_of_documentation_reworded
    after(InvoiceChangelog::RECORDED.sub(LATE, "- `invoice void` works on an invoice with no lines.\n"),
          ["CHANGELOG.md"])
    prepare

    assert_left_alone("lists nothing new since v0.4.0")
    assert_empty tracker.changes
  end
end
