# frozen_string_literal: true

require "cutter/build_cop/red_job"
require "support/job_times"

# How the jobs of one attempt of a run ended.
EndedJobs = Data.define(:red, :passed, :skipped) do
  def self.of(red, passed, known)
    # GitHub skipped each job of `known` that is neither red nor passed.
    listed = [*red, *passed].map(&:to_s)
    new(red: JobTimes.ended(red), passed: JobTimes.started(passed), skipped: known - listed)
  end

  def initialize(red:, passed:, skipped: ["${{ matrix.name }}"])
    # GitHub skipped a matrix, unless a test says otherwise.
    super
  end

  def in(attempt, of:)
    # The first of several attempts failed first.
    first = of > 1 ? earlier : self
    { 1 => first }.fetch(attempt, self)
  end

  def earlier
    # The jobs of an attempt before the newest, which failed first.
    with(red: JobTimes.first(red))
  end

  def never_ran = with(red: red.map { Cutter::BuildCop::RedJob.new(it.to_s, :canceled) }, passed: [])
end
