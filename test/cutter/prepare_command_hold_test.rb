# frozen_string_literal: true

require "test_helper"
require "support/prepare_test_case"

class PrepareCommandHoldTest < PrepareTestCase
  PREPARED = "3e1d2c4".ljust(40, "0").freeze
  UNDONE = "5a6b7c8".ljust(40, "0").freeze

  def test_waits_while_the_newest_run_of_the_branch_failed
    held(verdicts: { "trunk" => :failed })
    prepare

    assert_left_alone("trunk is red")
    assert_equal({ "red" => true }, ran.note)
  end

  def test_waits_for_an_earlier_version_that_is_neither_tagged_nor_taken_back
    held(trunk: [RELEASED, PREPARED, TIP], messages: { PREPARED => "chore: release v0.4.0" })
    prepare

    assert_left_alone("v0.4.0 isn't out yet")
  end

  def test_goes_on_once_the_earlier_version_is_taken_back_and_something_came_after
    held(trunk: [RELEASED, PREPARED, UNDONE, TIP],
         messages: { PREPARED => "chore: release v0.4.0", UNDONE => "revert: x\n\nThis reverts commit #{PREPARED}." })
    prepare

    assert_equal "0.4.0", outputs.fetch("version")
  end

  def test_waits_for_a_push_when_taking_the_version_back_was_the_last_that_happened
    held(trunk: [RELEASED, PREPARED, TIP],
         messages: { PREPARED => "chore: release v0.4.0", TIP => "revert: x\n\nThis reverts commit #{PREPARED}." })
    prepare

    assert_left_alone("Cutter took v0.4.0 back")
  end

  def test_waits_for_the_tag_of_a_1_0_0_that_a_person_wrote
    held({ "CHANGELOG.md" => InvoiceChangelog::RECORDED.sub("0.4.0", "1.0.0") })
    prepare

    assert_left_alone("1.0.0 waits for you to push the tag v1.0.0")
  end

  def test_gives_the_same_commit_when_the_run_runs_again
    made = "chore: release v0.4.0\n\nhttps://github.com/acme/invoice/actions/runs/7 made this commit.\n"
    held(trunk: [RELEASED, PREPARED, TIP], messages: { PREPARED => made })
    prepare

    assert_equal [PREPARED, "0.4.0", []], [*outputs.values_at("commit", "version"), pushed]
  end
end
