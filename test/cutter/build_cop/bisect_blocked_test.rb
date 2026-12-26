# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectBlockedTest < BisectTestCase
  # An outage keeps a trial in the middle of the batch from getting as far as
  # `test`: `build`, which `test` needs, fails there twice.

  def test_looks_at_the_trial_again_by_itself
    blocked_since(BuildCopClock::CREATED + 60)

    assert_equal [FakeCI::Rerun.new(10)], taken
  end

  def test_reports_it_until_the_next_look
    blocked_since(BuildCopClock::LATELY)
    short = SECOND.short

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. #{short} doesn't get as far as test in CI run " \
                 "[10](#{PAGE}/10), where build didn't pass, so the build cop can't tell whether that commit fails " \
                 "it, and reverts nothing. It runs the failed jobs at #{short} again, less and less often, until the " \
                 "run is 24 hours old, or has had the 50 reruns GitHub allows.", decision.summary
  end

  def test_leaves_it_to_a_person_once_the_run_has_had_every_rerun
    blocked_since(BuildCopClock::LATELY, Cutter::BuildCop::RunnerWait::RERUNS + 1)

    assert_match(/stays red until a person fixes it\.\z/, decision.summary)
  end

  private

  def blocked_since(time, attempt = 2)
    without_test(SECOND, [attempt, "failure"], [Cutter::BuildCop::RedJob.new("build", :failed, time)])
  end
end
