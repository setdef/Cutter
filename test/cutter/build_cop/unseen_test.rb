# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "cutter/build_cop/job_list"
require "cutter/build_cop/rerun"
require "cutter/build_cop/unseen"

class BuildCopUnseenTest < BuildCopTestCase
  def test_no_longer_says_the_branch_stays_red_beside_a_step_that_puts_it_right
    unseen = unseen(Cutter::BuildCop::Rerun.new(failure))

    assert_equal [false, "**trunk**: CI run [2](#{PAGE}/2) failed. Why. #{NEVER}"], [unseen.stops?, unseen.summary]
  end

  NEVER = Cutter::BuildCop::Unseen.why(Cutter::BuildCop::JobList.new([TEST])).freeze

  private

  def unseen(step)
    report = Cutter::BuildCop::Report.new(failure, "Why.")
    Cutter::BuildCop::Unseen.new(report, Cutter::BuildCop::JobList.new([TEST])).beside(step)
  end

  def failure
    branch = Cutter::BuildCop::Branch.new("trunk", RUNS, trials, BuildCopClock::WAIT)
    Cutter::BuildCop::Failure.new(branch, RUNS.first.latest("CI run"), github, clones)
  end
end
