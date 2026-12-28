# frozen_string_literal: true

require "cutter/build_cop/changed_files"
require "cutter/build_cop/commit"
require "support/fake_own_commits"
require "support/held_ci"

class FakeCI
  include FakeOwnCommits

  # GitHub as the build cop asks it, in memory, records each request: a
  # question by its name, and a change by what it asked for.
  Rerun = Data.define(:run)
  Canceled = Data.define(:run)
  Started = Data.define(:workflow, :branch)
  Listed = Data.define(:workflow, :since)
  Created = Data.define(:branch, :commit)
  AppCreated = Data.define(:branch, :commit)
  Deleted = Data.define(:branch)
  Branch = Data.define(:commit)

  attr_reader :requests

  def initialize(**held)
    @held = HeldCI.new(**HeldCI::NOTHING, **held)
    @requests = []
  end

  def changes
    # Every request but a question is a change.
    @requests.grep_v(Symbol).grep_v(Listed)
  end

  def problem = nil

  def file(_path, _commit) = @held.settings

  def branch(name)
    # A test of a renamed branch gives the names of those that are there.
    Branch.new((name if held.names.include?(name)))
  end

  def app? = @held.app

  def tags = @held.tags

  def runs(workflow, since)
    @requests << Listed.new(workflow, since)
    @held.error&.then { raise it }
    @held.runs
  end

  def attempt_jobs(run, attempt)
    @requests << :attempt_jobs
    @held.jobs_of(run, attempt)
  end

  def commits(base, head)
    @requests << :commits
    @held.between(base, head)
  end

  def changed_files(commit)
    @requests << :changed_files
    Cutter::BuildCop::ChangedFiles.new(@held.files.fetch(commit, []))
  end

  def rerun_failed_jobs(run) = @requests << Rerun.new(run)

  def cancel_run(run) = @requests << Canceled.new(run)

  def start_workflow(workflow, branch) = @requests << Started.new(workflow, branch)

  private

  attr_reader :held
end
