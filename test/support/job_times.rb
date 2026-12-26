# frozen_string_literal: true

require "cutter/build_cop/passed_job"
require "cutter/build_cop/red_job"
require "support/build_cop_clock"

module JobTimes
  # When the jobs that a test gives no time started and ended: each job that
  # passed started before each red one ended, so that they ran at once.
  STARTED = BuildCopClock::CREATED + 300
  ENDED = BuildCopClock::CREATED + 600

  def self.ended(jobs)
    jobs.map { Cutter::BuildCop::RedJob.new(it.to_s, it.ending, it.ended || ENDED) }
  end

  def self.started(jobs)
    jobs.map { it.is_a?(String) ? Cutter::BuildCop::PassedJob.new(it, STARTED) : it }
  end

  def self.red(ended) = Cutter::BuildCop::RedJob.new("test", :failed, ended)

  def self.passed_after(seconds)
    # A `test` that started that many seconds after the red one ended.
    Cutter::BuildCop::PassedJob.new("test", ENDED + seconds)
  end
end
