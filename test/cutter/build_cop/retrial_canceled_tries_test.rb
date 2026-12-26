# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialCanceledTriesTest < RetrialTestCase
  # GitHub canceled each run of the try, as it does one whose only job hangs past
  # its time limit.
  LIMIT = Cutter::BuildCop::RerunLimit::ATTEMPTS

  def test_counts_the_runs_of_a_try_that_were_canceled
    canceled_tries(LIMIT)

    assert_equal ["report", "", "2"], outputs
  end

  def test_says_that_the_tries_were_canceled
    canceled_tries(LIMIT)

    assert_includes decision.summary, "GitHub canceled 3 runs or more on `#{BRANCH}`, which tests #{PASSED.short}, " \
                                      "so the build cop can't tell whether that commit fails test, and reverts nothing."
  end

  def test_starts_the_try_again_until_then
    canceled_tries(LIMIT - 1)

    assert_equal [*STARTED, FakeCI::Rerun.new(2)], taken
  end

  private

  def canceled_tries(count)
    @tried = { BRANCH => Array.new(count) { ci_run(20 + it, PASSED, "cancelled") } }
  end
end
