# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectCanceledJobTest < BisectTestCase
  # The job passed at SECOND only before THIRD failed it, and GitHub canceled
  # it when the build cop ran it there again.
  EARLY = HeldCI::Ended.new([], [JobTimes.passed("test", JobTimes::STARTED - 1, 6)])
  CANCELED = HeldCI::Ended.new([Cutter::BuildCop::RedJob.new("test", :canceled)], [])

  def initialize(name)
    super
    tried_with(SECOND, [2, "cancelled"])
    failing(THIRD)
    hold(attempts: { [10, 1] => Cutter::BuildCop::Attempt.new(1, "success") })
    asked = github.method(:attempt_jobs)
    github.define_singleton_method(:attempt_jobs) do |run, attempt|
      run == 10 ? [EARLY, CANCELED].fetch(attempt - 1) : asked.call(run, attempt)
    end
  end

  def test_runs_the_failed_jobs_there_again
    assert_equal [10, 11, 2].map { FakeCI::Rerun.new(it) }, taken
  end

  def test_says_so
    assert_includes decision.summary, "it runs the failed jobs again at the commit before, #{SECOND.short}, in CI run"
  end
end
