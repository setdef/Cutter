# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectRerunsTest < BisectTestCase
  def test_runs_the_failed_jobs_of_a_trial_again_before_it_judges_the_commit
    tried_with(SECOND, [1, "failure"])

    assert_equal [["rerun", "", "10"], false], [outputs, decision.stops?]
  end

  def test_says_it_runs_the_trials_failed_jobs_again
    tried_with(SECOND, [1, "failure"])

    assert_equal "**trunk**: CI run [10](#{PAGE}/10) (on `#{BRANCHES.fetch(SECOND)}`, which tests #{SECOND.short}) " \
                 "failed. A failed job could be flaky, so the build cop runs its failed jobs again, once: test.",
                 decision.summary
  end

  def test_takes_the_rerun_of_the_trial
    tried_with(SECOND, [1, "failure"])

    assert_equal [nil, [FakeCI::Rerun.new(10)]], [decision.take(live), github.changes]
  end

  def test_waits_for_the_rerun_of_a_trial
    tried(SECOND, again(10, SECOND, nil))

    assert_equal ["none", "bisect/#{SECOND.sha}"], [decision.action, decision.summary[%r{bisect/\h+}]]
  end
end
