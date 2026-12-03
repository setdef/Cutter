# frozen_string_literal: true

require "test_helper"
require "support/carrier_test_case"

class CarrierRedTest < CarrierTestCase
  BROKEN = "`release/1.0` is red, and fixes wait for it"

  def test_files_a_concern_for_a_line_red_for_its_own_cause
    assert_equal BROKEN, title(PICK, PERSON)
  end

  def test_files_a_concern_for_a_line_red_with_a_fix_cutter_carried_on_its_tip
    assert_equal "`release/1.0` waits for a revert of a fix", title(PERSON, PICK)
  end

  def test_waits_with_no_concern_on_a_line_whose_tip_reverts_a_fix_cutter_carried
    assert_nil concern(PICK, CarrierFixtures.revert(PICK))
  end

  def test_files_a_concern_for_a_red_line_with_no_commit_of_its_own
    assert_equal BROKEN, title
  end

  def test_files_a_concern_for_a_line_whose_tip_reverts_a_commit_cutter_didnt_carry
    assert_equal BROKEN, title(PERSON, CarrierFixtures.revert(PERSON))
  end

  private

  def concern(*commits)
    hold(commits: { "release/1.0" => commits })
    outcome(:failed).concern
  end

  def title(*) = concern(*).title
end
