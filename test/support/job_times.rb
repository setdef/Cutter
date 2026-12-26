# frozen_string_literal: true

require "cutter/build_cop/passed_job"
require "cutter/build_cop/red_job"
require "support/build_cop_clock"

module JobTimes
  # When the jobs that a test gives no time started and ended: each job that
  # passed started before each red one ended, so that they ran at once.
  STARTED = BuildCopClock::CREATED + 300
  ENDED = BuildCopClock::CREATED + 600
  # How long such a job ran.
  LENGTH = 300

  def self.ended(jobs)
    jobs.map { with_times(it) }
  end

  def self.started(jobs)
    jobs.map { it.is_a?(String) ? passed(it, STARTED) : with_end(it) }
  end

  def self.with_times(job)
    ended = job.ended || ENDED
    Cutter::BuildCop::RedJob.new(job.to_s, job.ending, ended, job.started || (ended - LENGTH))
  end

  def self.with_end(job)
    stretch = job.stretch
    started = stretch.started
    started && !stretch.ended ? passed(job.to_s, started, job.id) : job
  end

  def self.passed(name, started, id = 0) = Cutter::BuildCop::PassedJob.new(name, started, started + LENGTH, id:)

  def self.red(ended) = Cutter::BuildCop::RedJob.new("test", :failed, ended)

  def self.passed_after(seconds)
    # A `test` that started that many seconds after the red one ended.
    Cutter::BuildCop::PassedJob.new("test", ENDED + seconds)
  end
end
