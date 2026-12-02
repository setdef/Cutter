# frozen_string_literal: true

require "cutter/build_cop/commit"

class FakeCI
  # GitHub as the build cop asks it, in memory, records each request: a
  # question by its name, and a change by what it asked for.
  Rerun = Data.define(:run)
  Started = Data.define(:workflow, :branch)
  Listed = Data.define(:workflow, :since)
  # What GitHub holds, which a test sets and the fake only reads: the CI runs
  # of each branch, newest first, each run's red jobs by its ID, trunk's
  # commits, oldest first, the files each commit changes, by its SHA, and an
  # error that the list of runs raises.
  Held = Data.define(:runs, :jobs, :trunk, :files, :error)

  attr_reader :requests

  def initialize(runs: {}, jobs: {}, trunk: [], files: {}, error: nil)
    @held = Held.new(runs:, jobs:, trunk:, files:, error:)
    @requests = []
  end

  def changes = @requests.grep(Rerun) + @requests.grep(Started)

  def problem = nil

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

  def after(base) = @held.trunk.drop_while { it.sha != base }.drop(1)

  def tips = { "trunk" => @held.trunk.last.sha }
end
