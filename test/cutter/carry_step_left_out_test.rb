# frozen_string_literal: true

require "test_helper"
require "support/carry_step_test_case"

class CarryStepLeftOutTest < CarryStepTestCase
  # Cutter's commit on the line, which the run tested and released.
  RELEASED = "e" * 40

  def test_files_an_issue_for_a_fix_whose_cherry_pick_conflicts
    fix = CarrierFixtures::ROUNDS
    @clones = FakeLineClones.new(fixes: [fix], problems: { fix.sha => "its cherry-pick conflicts in lib/total.rb" })
    published

    assert_equal [["Fixes wait for `release/1.0`"], []], desk.settled
  end

  def test_looks_at_its_own_line_again_once_the_lines_run_released_from_it
    released_from_line
    carry("CUTTER_PUBLISHED" => "true", "CUTTER_RELEASES" => ReleasesOutput.of("v1.0.4", commit: RELEASED),
          "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "release/1.0")

    assert_equal [[], ["carry release/1.0"]], desk.settled
  end

  private

  def released_from_line
    line = { "release/1.0" => RELEASED }
    hold(tips: line, branches: line, jobs: [Cutter::Job.new(9, "release", nil)])
    @clones = FakeLineClones.new
  end
end
