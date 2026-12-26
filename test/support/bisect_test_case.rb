# frozen_string_literal: true

require "cutter/build_cop/idle"
require "support/build_cop_test_case"
require "support/live_hands"
require "support/trial_starts"

class BisectTestCase < BuildCopTestCase
  include LiveHands

  # Trunk passed on PASSED, then took four commits, and the run of the last,
  # BROKE, failed twice: the build cop bisects them. Its first try is SECOND,
  # in the middle.
  FIRST = commit("reads TSV")
  SECOND = commit("writes TSV")
  THIRD = commit("reads JSON")
  # The parent of each commit BuildCopTestCase makes.
  PARENT = Cutter::BuildCop::Commit.new(sha: "0" * 40, message: "feat: reads CSV", parents: [])
  BRANCHES = [FIRST, SECOND, THIRD, BROKE, PARENT].to_h { [it, "bisect/#{it.sha}"] }.freeze

  def initialize(name)
    super
    hold(trunk: [PASSED, FIRST, SECOND, THIRD, BROKE])
    @starts = TrialStarts.new(BRANCHES)
    @bisects = @tried = {}
    @red = {}
  end

  private

  attr_reader :starts

  def tried(commit, *runs)
    # The CI runs on `bisect/SHA`, newest first, of each commit the build
    # cop tried.
    @bisects["bisect/#{commit.sha}"] = runs
  end

  def assert_tries(commit) = assert_match(/judge #{commit.short} by/, decision.summary)

  def tried_with(commit, attempt, jobs = [TEST])
    # A CI run on `bisect/SHA` of `commit`, whose latest attempt is `attempt`, its number and conclusion,
    # with `jobs` red. Each run's ID is the next after 9. A trial fails once a
    # rerun of its failed jobs has failed.
    id = 10 + @bisects.size
    @red[id] = jobs
    hold_jobs(@red)
    tried(commit, attempted(id, commit, Cutter::BuildCop::Attempt.new(*attempt)))
  end

  def failing(commit) = tried_with(commit, [2, "failure"])

  def failing_lately(commit)
    # As failing, so late that no look at it is due yet.
    tried_with(commit, [2, "failure"], [Cutter::BuildCop::RedJob.new("test", :failed, BuildCopClock::LATELY)])
  end

  def failing_to_the_end(commit)
    # As failing, once the run has had every rerun GitHub allows.
    tried_with(commit, [Cutter::BuildCop::RunnerWait::RERUNS + 1, "failure"])
  end

  def first_failing_as_its_parent
    [SECOND, FIRST].each { failing(it) }
    failing_to_the_end(PARENT)
  end

  def passing(commit) = tried_with(commit, [1, "success"], [])

  def without_test(commit, attempt, jobs = [])
    # As tried_with, for a run in which the job that failed on the branch
    # didn't run, as GitHub leaves out a job whose `if:` is false.
    tried_with(commit, attempt, jobs)
    hold(passed: { **held.fetch(:passed, {}), 9 + @bisects.size => ["lint"] })
  end

  def branched(*tried)
    # The branches of `tried` are still there, beside a branch of another
    # bisection. Returns their deletions.
    branches = BRANCHES.values_at(*tried)
    hold(branches: [*branches, "bisect/#{'f' * 40}"])
    branches.map { FakeCI::Deleted.new(it) }
  end
end
