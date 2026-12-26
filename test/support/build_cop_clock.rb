# frozen_string_literal: true

require "cutter/build_cop/runner_wait"

module BuildCopClock
  NOW = Time.utc(2026, 12, 2, 7, 0, 0)
  # The runs the tests hold were created an hour before the build cop's.
  CREATED = NOW - 3600
  # So late that the build cop doesn't look again yet at what failed then.
  LATELY = NOW - 60
  WAIT = Cutter::BuildCop::RunnerWait.new(NOW)
end
