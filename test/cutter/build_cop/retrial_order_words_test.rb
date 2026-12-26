# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialOrderWordsTest < RetrialTestCase
  SAID = "**trunk**: CI run [2](#{PAGE}/2) failed. It failed again, but the commit before it, #{PASSED.short}, " \
         "passed test in CI run [9](#{PAGE}/9)".freeze

  def test_says_why_it_runs_the_commit_alone_again
    passed_at(JobTimes::ENDED)

    assert_equal "#{SAID} only after the failure, so the failure may have ended. The build cop runs the failed jobs " \
                 "again, to see whether they still fail.", decision.summary
  end

  def test_says_why_it_runs_both_again
    passed_at(JobTimes::STARTED - 1)

    assert_equal "#{SAID} only before the failure, so the build cop runs its failed jobs again: test. At the same " \
                 "time, to tell whether the failure began outside the repository, it runs test again at the commit " \
                 "before, #{PASSED.short}, in CI run [9](#{PAGE}/9).", decision.summary
  end

  private

  def passed_at(started) = before([1, "success"], passed: [JobTimes.passed("test", started)])
end
