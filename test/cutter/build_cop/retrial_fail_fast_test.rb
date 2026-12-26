# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialFailFastTest < RetrialTestCase
  # `test` and `windows` are jobs of one matrix, which has GitHub's default
  # `fail-fast`. An outage fails both, and GitHub cancels whichever is slower.
  CUT = Cutter::BuildCop::RedJob.new("test", :canceled)

  def test_goes_on_looking_when_a_sibling_fails_first_in_a_look
    fails_first_at(JobTimes::ENDED)

    assert_equal [["rerun", "", "9"], [FakeCI::Rerun.new(TRY)]], [outputs, taken]
  end

  def test_reports_the_failure_as_no_commits_until_the_next_look
    fails_first_at(BuildCopClock::LATELY)

    assert_equal "report", decision.action
    assert_includes decision.summary, "doesn't get as far as test in CI run [9](#{PAGE}/9), where windows and test " \
                                      "didn't pass, so the failure isn't #{BROKE.short}'s"
  end

  def test_stops_looking_after_githubs_limit
    fails_first_at(BuildCopClock::LATELY, Cutter::BuildCop::RunnerWait::RERUNS + 1)

    assert_match(/until a person fixes it\.\z/, decision.summary)
  end

  private

  def fails_first_at(time, attempt = 3)
    windows = Cutter::BuildCop::RedJob.new("windows", :failed, time)
    before([attempt, "failure"], red: [windows, CUT], passed: [])
  end
end
