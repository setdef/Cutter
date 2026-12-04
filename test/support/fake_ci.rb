# frozen_string_literal: true

require "cutter/build_cop/commit"

class FakeCI
  # GitHub as the build cop asks it, in memory, records each request: a
  # question by its name, and a change by what it asked for.
  Rerun = Data.define(:run)
  Started = Data.define(:workflow, :branch)
  Listed = Data.define(:workflow, :since)
  Created = Data.define(:branch, :commit)
  AppCreated = Data.define(:branch, :commit)
  Deleted = Data.define(:branch)
  # What GitHub holds, which a test sets and the fake only reads: the CI runs
  # of each branch, newest first, each run's red jobs by its ID, trunk's
  # commits, oldest first, the files each commit changes, by its SHA, an
  # error that the list of runs raises, the names of the branches that
  # start with `bisect/`, the runs of each branch of another workflow, by
  # its file name, such as `per-push.yml`, and whether the build cop has a
  # GitHub App.
  Held = Data.define(:runs, :jobs, :trunk, :files, :error, :branches, :pushes, :app)
  NOTHING = { runs: {}, jobs: {}, trunk: [], files: {}, error: nil, branches: [], pushes: {}, app: false }.freeze

  attr_reader :requests

  def initialize(**held)
    @held = Held.new(**NOTHING, **held)
    @requests = []
  end

  def changes
    # Every request but a question is a change.
    @requests.grep_v(Symbol).grep_v(Listed)
  end

  def problem = nil

  def file(_path, _commit) = nil

  def app? = @held.app

  def runs(workflow, since)
    @requests << Listed.new(workflow, since)
    @held.error&.then { raise it }
    @held.runs
  end

  def red_jobs(run, _attempt)
    @requests << :red_jobs
    @held.jobs.fetch(run)
  end

  def commits(base, head)
    @requests << :commits
    after = after(base)
    # A head that isn't after the base has no commits the base lacks.
    tip = tips.fetch(head, head)
    after.take((after.index { it.sha == tip } || -1) + 1)
  end

  def changed_files(commit)
    @requests << :changed_files
    @held.files.fetch(commit, [])
  end

  def rerun_failed_jobs(run) = @requests << Rerun.new(run)

  def start_workflow(workflow, branch) = @requests << Started.new(workflow, branch)

  private

  attr_reader :held

  def after(base) = @held.trunk.drop_while { it.sha != base }.drop(1)

  def tips = { "trunk" => @held.trunk.last.sha }
end
