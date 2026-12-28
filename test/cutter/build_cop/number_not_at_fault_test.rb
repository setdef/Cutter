# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class NumberNotAtFaultTest < BuildCopTestCase
  # Run 2, for the commit BROKE, made Cutter's commit for v0.4.0, and failed
  # twice.
  MADE = commit("made", "chore: release v0.4.0\n\n#{PAGE}/2 made this commit.\n")
  UNDONE = commit("undone", "revert: chore: release v0.4.0\n\nThis reverts commit #{MADE.sha}.\n")

  def test_has_nothing_to_tell_when_the_run_that_made_it_failed_once
    # Its second try passed, and nothing came out for another reason.
    hold(trunk: [PASSED, BROKE, MADE, UNDONE],
         runs: [ci_run(3, UNDONE, "success"), again(2, BROKE, "success"), ci_run(1, PASSED, "success")])

    assert_equal "none", decision.action
  end

  def test_has_nothing_to_tell_when_no_runner_took_the_job_that_failed
    hold(trunk: [PASSED, BROKE, MADE, UNDONE], runs: [ci_run(3, UNDONE, "success"), *RUNS],
         jobs: { 2 => [Cutter::BuildCop::RedJob.new("test", :stranded)] })

    assert_equal "none", decision.action
  end

  def test_has_nothing_to_tell_of_a_commit_that_another_run_made
    made = commit("other", MADE.message.sub("/2 made", "/5 made"))
    undone = commit("gone", "revert: x\n\nThis reverts commit #{made.sha}.\n")
    hold(trunk: [PASSED, BROKE, made, undone], runs: [ci_run(3, undone, "success"), *RUNS])

    assert_equal "none", decision.action
  end
end
