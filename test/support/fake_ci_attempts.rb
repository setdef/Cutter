# frozen_string_literal: true

require "support/fake_ci"

class FakeCIAttempts < FakeCI
  # FakeCI that also holds the attempts of runs, by the run's ID and the
  # attempt's number, and records each question about one, and each
  # question and change about the branches that start with `bisect/`.
  JobRerun = Data.define(:job)
  Branch = Data.define(:commit)

  def initialize(attempts: {}, **held)
    super(**held)
    @attempts = attempts
  end

  def branch(name)
    # A test of a renamed branch gives the names of those that are there.
    Branch.new((name if held.names.include?(name)))
  end

  def runs(workflow, since)
    all = super
    held.pushes.fetch(workflow, all)
  end

  def attempt_jobs(run, number)
    # An attempt that a test says GitHub canceled ran none of its jobs.
    ended = super
    @attempts[[run, number]]&.told? == false ? ended.never_ran : ended
  end

  def attempt(run, number)
    requests << :attempt
    @attempts.fetch([run, number])
  end

  def bisect_branches
    requests << :bisect_branches
    held.branches
  end

  def rerun_job(job) = requests << JobRerun.new(job)

  def create_branch(branch, commit) = requests << Created.new(branch, commit)

  def create_branch_with_app(branch, commit) = requests << AppCreated.new(branch, commit)

  def delete_branch(branch) = requests << Deleted.new(branch)
end
