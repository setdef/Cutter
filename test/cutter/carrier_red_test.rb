# frozen_string_literal: true

require "test_helper"
require "support/carrier_test_case"

class CarrierRedTest < CarrierTestCase
  BROKEN = "`release/1.0` is red, and fixes wait for it"
  # Two fixes that Cutter carried in one push, whose run on the tip failed,
  # and the revert of the newest.
  UNDONE = CarrierFixtures.revert(DUE_PICK)
  PUSHED = { PICK.sha => :untested, DUE_PICK.sha => :untested, UNDONE.sha => :failed }.freeze

  def test_files_a_concern_for_a_line_red_for_its_own_cause
    assert_equal BROKEN, title(PICK, PERSON)
  end

  def test_files_a_concern_for_a_line_red_with_a_fix_cutter_carried_on_its_tip
    assert_equal "`release/1.0` waits for a revert of a fix", title(PERSON, PICK)
  end

  def test_waits_with_no_concern_on_a_line_whose_tip_reverts_a_fix_cutter_carried_and_another_is_left_to_revert
    assert_empty titles(PICK, DUE_PICK, UNDONE, verdicts: PUSHED)
  end

  def test_files_a_concern_for_a_line_whose_tip_reverts_the_last_fix_cutter_carried_since_its_passing_run
    assert_equal BROKEN, title(PICK, DUE_PICK, UNDONE, CarrierFixtures.revert(PICK, "8"), verdicts: PUSHED)
  end

  def test_files_a_concern_for_a_line_whose_other_fix_passed_before_the_fix_its_tip_reverts
    verdicts = { **PUSHED, PICK.sha => :passed }

    assert_equal BROKEN, title(PICK, DUE_PICK, UNDONE, verdicts:)
  end

  def test_files_a_concern_for_a_red_line_with_no_commit_of_its_own
    assert_equal BROKEN, title
  end

  def test_files_a_concern_for_a_line_whose_tip_reverts_a_commit_cutter_didnt_carry
    assert_equal BROKEN, title(PERSON, CarrierFixtures.revert(PERSON))
  end

  private

  def titles(*commits, verdicts: {})
    hold(commits: { "release/1.0" => commits }, verdicts:)
    outcome(:failed).concerns.map(&:title)
  end

  def title(*, **) = titles(*, **).fetch(0)
end
