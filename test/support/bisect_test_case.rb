# frozen_string_literal: true

require "cutter/build_cop/idle"
require "cutter/build_cop/live"
require "cutter/build_cop/workflows"
require "support/build_cop_test_case"

class BisectTestCase < BuildCopTestCase
  # Trunk passed on PASSED, then took four commits, and the run of the last,
  # BROKE, failed twice: the build cop bisects them. Its first try is SECOND,
  # in the middle.
  FIRST = commit("reads TSV")
  SECOND = commit("writes TSV")
  THIRD = commit("reads JSON")
  # The parent of each commit BuildCopTestCase makes.
  PARENT = Cutter::BuildCop::Commit.new(sha: "0" * 40, message: "feat: reads CSV", parents: [])
  BRANCHES = [FIRST, SECOND, THIRD, PARENT].to_h { [it, "bisect/#{it.sha}"] }.freeze

  def initialize(name)
    super
    hold(trunk: [PASSED, FIRST, SECOND, THIRD, BROKE])
    @bisects = {}
    @red = {}
  end

  private

  def tried(commit, *runs)
    # The CI runs on `bisect/SHA`, newest first, of each commit the build
    # cop tried.
    @bisects["bisect/#{commit.sha}"] = runs
  end

  def trials = Cutter::BuildCop::Trials.new(@bisects, github)

  def live = Cutter::BuildCop::Live.new(github, Cutter::BuildCop::Workflows.new("ci.yml", nil))

  def assert_tries(commit) = assert_match(/judge #{commit.short} by/, decision.summary)

  def tried_with(commit, conclusion, jobs = [TEST])
    # A CI run on `bisect/SHA` of `commit`, with `jobs` red. Each run's ID
    # is the next after 9.
    id = 10 + @bisects.size
    @red[id] = jobs
    hold(jobs: { 2 => [TEST], **@red })
    tried(commit, ci_run(id, commit, conclusion))
  end

  def failing(commit) = tried_with(commit, "failure")

  def passing(commit) = tried_with(commit, "success", [])
end
