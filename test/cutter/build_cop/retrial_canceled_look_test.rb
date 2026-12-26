# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"

class BuildCopRetrialCanceledLookTest < RetrialTestCase
  # The commit before failed twice, the last time 50 minutes ago, and GitHub
  # canceled the job in the look after it, which hung.

  def initialize(name)
    super
    before([3, "cancelled"], red: [JobTimes.red(BuildCopClock::CREATED + 600)])
    hold(attempts: { [TRY, 2] => Cutter::BuildCop::Attempt.new(2, "failure") })
  end

  def test_waits_as_long_after_a_look_that_was_canceled
    canceled_at(BuildCopClock::LATELY)

    assert_equal "report", decision.action
  end

  def test_looks_again_once_as_long_has_gone_by_since_that_look
    canceled_at(BuildCopClock::CREATED + 1800)

    assert_equal ["rerun", "", TRY.to_s], outputs
  end

  private

  def canceled_at(time)
    canceled = HeldCI::Ended.new([Cutter::BuildCop::RedJob.new("test", :canceled, time)], [])
    answer_attempts { |_run, attempt| canceled if attempt == 3 }
  end
end
