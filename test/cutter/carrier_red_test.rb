# frozen_string_literal: true

require "test_helper"
require "support/carrier_test_case"

class CarrierRedTest < CarrierTestCase
  BROKEN = "Fixes wait for `release/1.0`"
  # What a run there leaves: Cutter's commit for the release, on the fixes that
  # it brought, and the build cop's reverts, one after another.
  RELEASE = CarrierFixtures.commit("7", "chore: release v1.0.1\n")
  TAKEN = CarrierFixtures.revert(RELEASE, "6")
  UNDONE = CarrierFixtures.revert(DUE_PICK)
  LAST = CarrierFixtures.revert(PICK, "8")

  def test_waits_while_the_build_cop_has_a_fix_left_to_revert
    [[PICK], [PICK, RELEASE], [PICK, RELEASE, TAKEN], [PICK, DUE_PICK, RELEASE, TAKEN, UNDONE]].each do |commits|
      assert_empty titles(*commits), commits.last.subject
    end
  end

  def test_says_so_in_a_notice
    failing(PICK, RELEASE)

    assert_includes said(:failed).join, "::notice::The run on aaaaaaa, the tip of release/1.0, failed, and the build " \
                                        "cop has a fix there left to revert"
  end

  def test_files_a_concern_once_every_fix_is_reverted_and_the_line_is_still_red
    assert_equal [BROKEN], titles(PICK, DUE_PICK, RELEASE, TAKEN, UNDONE, LAST)
  end

  def test_files_a_concern_for_a_line_that_a_person_broke_after_a_fix_passed
    assert_equal [BROKEN], titles(PICK, PERSON, verdicts: { PICK.sha => :passed })
  end

  def test_files_a_concern_for_a_red_line_with_no_commit_of_its_own
    assert_equal [BROKEN], titles
  end

  private

  def titles(*, **)
    failing(*, **)
    outcome(:failed).concerns.map(&:title)
  end

  def failing(*commits, verdicts: {})
    # No commit of the line has passed, unless a test says so.
    hold(commits: { "release/1.0" => commits }, verdicts: { **commits.to_h { [it.sha, :failed] }, **verdicts })
  end
end
