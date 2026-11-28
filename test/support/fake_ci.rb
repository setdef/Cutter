# frozen_string_literal: true

require "cutter/build_cop/commit"

class FakeCI
  # GitHub as the build cop asks it, in memory, records each request: a
  # question by its name, and a change by what it asked for.
  Rerun = Data.define(:run)
  Started = Data.define(:workflow, :branch)
  # What GitHub holds, which a test sets and the fake only reads: each run's
  # red jobs by its ID, trunk's commits, oldest first, and the files each
  # commit changes, by its SHA.
  Held = Data.define(:jobs, :trunk, :files)

  attr_reader :requests

  def initialize(jobs: {}, trunk: [], files: {})
    @held = Held.new(jobs:, trunk:, files:)
    @requests = []
  end

  def changes = @requests.grep(Rerun) + @requests.grep(Started)

  def red_jobs(run)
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
