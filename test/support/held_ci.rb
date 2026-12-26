# frozen_string_literal: true

require "cutter/build_cop/changed_files"
require "support/job_times"

class HeldCI < Data.define(:runs, :jobs, :trunk, :files, :error, :branches, :pushes, :app, :passed)
  # What GitHub holds, which a test sets and FakeCI only reads: the CI runs of
  # each branch, newest first, each run's red jobs by its ID, trunk's commits,
  # oldest first, the files each commit changes, by its SHA, an error that the
  # list of runs raises, the names of the branches that start with `bisect/`,
  # the runs of each branch of another workflow, by its file name, such as
  # `per-push.yml`, whether the build cop has a GitHub App, and the names of
  # the jobs that passed in a run, by its ID, where a test says which.
  NOTHING = { runs: {}, jobs: {}, trunk: [], files: {}, error: nil, branches: [], pushes: {}, app: false,
              passed: {} }.freeze

  # How the jobs of one attempt of a run ended.
  Ended = Data.define(:red, :passed) do
    def earlier
      # The jobs of an attempt before the newest, which failed first.
      with(red: JobTimes.first(red))
    end
  end

  def jobs_of(run, attempt)
    # A run whose red jobs a test gives has two jobs, and those that aren't red
    # passed, and those whose passed jobs a test gives has those too. Any other
    # has none yet.
    red = jobs.fetch(run, [])
    ended = Ended.new(JobTimes.ended(red), JobTimes.started(names_of(run, red)))
    # The first of several attempts failed first.
    first = attempts_of(run) > 1 ? ended.earlier : ended
    { 1 => first }.fetch(attempt, ended)
  end

  def names_of(run, red) = passed.fetch(run) { jobs.key?(run) ? %w[test lint] - red.map(&:to_s) : [] }

  def attempts_of(run)
    # A run that the test lists nowhere has had two attempts.
    runs.values.flatten.to_h { [it.id, it.attempts] }.fetch(run, 2)
  end

  def changed(commit) = Cutter::BuildCop::ChangedFiles.new(files.fetch(commit, []))
end
