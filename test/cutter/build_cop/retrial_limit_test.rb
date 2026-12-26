# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialLimitTest < RetrialTestCase
  LIMIT = Cutter::BuildCop::Reruns::ATTEMPTS

  def test_says_why_it_gives_up
    passed_three_times

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. It failed again, but the commit before it, " \
                 "#{PASSED.short}, passed test in CI run [9](#{PAGE}/9) only at another time. The build cop runs the " \
                 "two again only until the job has had 3 attempts, and it never ran at both at once, so the build " \
                 "cop can't tell whether the failure is #{BROKE.short}'s, and reverts nothing. trunk stays red until " \
                 "a person fixes it.", decision.summary
  end

  def test_leaves_the_branch_to_a_person_and_deletes_the_trys_branch
    hold(branches: [BRANCH])
    passed_three_times

    assert_equal [true, [FakeCI::Deleted.new(BRANCH)]], [decision.stops?, taken]
  end

  def test_counts_a_pass_that_a_rerun_of_other_jobs_carried_over_once
    before([LIMIT, "success"], passed: [JobTimes.passed_after(60)])

    assert_equal "rerun", decision.action
  end

  private

  def passed_three_times
    before([LIMIT, "success"])
    answer_attempts do |run, attempt|
      HeldCI::Ended.new([], [JobTimes.passed("test", JobTimes::ENDED + (attempt * 600))]) if run == TRY
    end
  end
end
