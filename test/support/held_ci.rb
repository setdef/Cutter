# frozen_string_literal: true

require "cutter/build_cop/changed_files"
require "support/ended_jobs"

class HeldCI < Data.define(:runs, :jobs, :trunk, :files, :error, :branches, :pushes, :app, :passed, :lacking,
                           :names, :tags, :settings, :branch)
  # What GitHub holds, which a test sets and FakeCI only reads: the CI runs of
  # each branch, newest first, each run's red jobs by its ID, the commits of
  # `branch`, oldest first, the files each commit changes, by its SHA, an error
  # that the list of runs raises, the names of the branches that start with
  # `bisect/`, the runs of each branch of another workflow, by its file name,
  # such as `per-push.yml`, whether the build cop has a GitHub App, the names of
  # the jobs that passed in a run, by its ID, where a test says which, and those
  # that a run's workflow lacks. GitHub skipped any other job in a run. The
  # names are those of the branches that a run looks for and finds.
  NOTHING = { runs: {}, jobs: {}, trunk: [], files: {}, error: nil, branches: [], pushes: {}, app: false,
              passed: {}, lacking: {}, names: ["trunk"], tags: {}, settings: nil,
              branch: "trunk" }.freeze

  Ended = EndedJobs

  def jobs_of(run, attempt)
    # A run whose red jobs a test gives has two jobs, and those that aren't red
    # passed, and those whose passed jobs a test gives has those too. Any other
    # has none yet.
    red = jobs.fetch(run, [])
    EndedJobs.of(red, names_of(run, red), known_to(run)).in(attempt, of: attempts_of(run))
  end

  def known_to(run)
    # The jobs of the run's workflow.
    [*jobs.values.flatten.map(&:to_s), "test", "lint"].uniq - lacking.fetch(run, [])
  end

  def names_of(run, red) = passed.fetch(run) { jobs.key?(run) ? %w[test lint] - red.map(&:to_s) : [] }

  def attempts_of(run)
    # A run that the test lists nowhere has had two attempts.
    runs.values.flatten.to_h { [it.id, it.attempts] }.fetch(run, 2)
  end

  def between(base, head)
    # A head that comes before the base has no commits that the base lacks.
    upto(head == branch ? trunk.last.sha : head) - upto(base)
  end

  def upto(commit)
    last = trunk.map(&:sha).index(commit)
    last ? trunk[..last] : []
  end

  def changed(commit) = Cutter::BuildCop::ChangedFiles.new(files.fetch(commit, []))
end
