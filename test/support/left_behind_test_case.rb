# frozen_string_literal: true

require "support/build_cop_test_case"

class LeftBehindTestCase < BuildCopTestCase
  # Run 2, for BROKE, made Cutter's commit MADE for v0.4.0, and somebody pushed
  # NEXT since.
  MADE = commit("made", "chore: release v0.4.0\n\n#{PAGE}/2 made this commit.\n")
  NEXT = commit("next")
  FIRST = ci_run(1, PASSED, "success")
  GREEN = ci_run(3, NEXT, "success")

  private

  def behind(*runs, **held)
    hold(trunk: [PASSED, BROKE, MADE, NEXT], runs: [*runs, FIRST], **held)
  end

  def ran(conclusion, attempt: 1) = attempted(2, BROKE, Cutter::BuildCop::Attempt.new(attempt, conclusion))

  def written = clones.events.fetch(0).fetch(1)

  def assert_reported(commit, why)
    assert_equal ["report", commit.sha, true], [decision.action, decision.commit, decision.stops?]
    assert_includes decision.summary, why
  end

  def assert_taken_back
    assert_equal ["revert", MADE.sha], [decision.action, decision.commit], decision.summary
  end
end
