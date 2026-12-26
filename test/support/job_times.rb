# frozen_string_literal: true

require "cutter/build_cop/passed_job"
require "cutter/build_cop/red_job"
require "support/build_cop_clock"

module JobTimes
  # When the jobs that a test gives no time started and ended: each red one
  # failed first in an earlier attempt, which ended when each job that passed
  # started, and failed again from then on.
  STARTED = BuildCopClock::CREATED + 300
  ENDED = BuildCopClock::CREATED + 600
  # How long such a job ran.
  LENGTH = 300

  def self.ended(jobs)
    jobs.map { with_times(it) }
  end

  def self.started(jobs)
    jobs.map { it.is_a?(String) ? passed(it, STARTED) : it }
  end

  def self.first(jobs)
    jobs.map { Cutter::BuildCop::RedJob.new(it.to_s, it.ending, STARTED, STARTED - LENGTH) }
  end

  def self.with_times(job)
    ended = job.ended || ENDED
    Cutter::BuildCop::RedJob.new(job.to_s, job.ending, ended, job.started || (ended - LENGTH), id: job.id)
  end

  def self.passed(name, started, id = 0) = Cutter::BuildCop::PassedJob.new(name, started, id:)

  def self.red(ended) = Cutter::BuildCop::RedJob.new("test", :failed, ended)

  def self.numbered(ended, id) = Cutter::BuildCop::RedJob.new("test", :failed, ended, ended - LENGTH, id:)

  def self.passed_after(seconds)
    # A `test` that started that many seconds after the red one ended.
    Cutter::BuildCop::PassedJob.new("test", ENDED + seconds)
  end
end
