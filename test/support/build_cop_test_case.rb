# frozen_string_literal: true

require "forwardable"
require "cutter/build_cop/branch"
require "cutter/build_cop/followed"
require "cutter/build_cop/red_job"
require "cutter/build_cop/trial_branches"
require "support/build_cop_clock"
require "support/ci_records"
require "support/fake_ci_attempts"
require "support/fake_clones"
require "support/held_failures"
require "support/tried_before"

class BuildCopTestCase < Minitest::Test
  extend Forwardable
  include HeldFailures
  include TriedBefore

  singleton_class.extend(Forwardable)
  singleton_class.def_delegators(:CIRecords, *CIRecords::MADE)
  def_delegators(:CIRecords, *CIRecords::MADE)
  PAGE = CIRecords::PAGE

  TEST = Cutter::BuildCop::RedJob.new("test")

  # Trunk passed on the first commit, and failed on the second, twice.
  BROKE = commit("writes CSV")
  RUNS = [again(2, BROKE, "failure"), ci_run(1, PASSED, "success")].freeze

  def initialize(name)
    super
    @tried = TRIED
    @held = { runs: RUNS, jobs: { 2 => [TEST] }, trunk: [PASSED, BROKE], files: {} }
    @clones = FakeClones.new
  end

  private

  attr_reader :clones, :held

  def hold(**held) = @held.merge!(held)

  def github = @github ||= FakeCIAttempts.new(**world, runs: { "trunk" => @held.fetch(:runs), **@tried })

  def world
    # Each job that is red in a run passed in the first, the last that passed.
    every = [*jobs.values.flatten.map(&:to_s), "test", "lint"].uniq
    { **@held, jobs:, passed: { 1 => every, **@held.fetch(:passed, {}) } }
  end

  def jobs = { 9 => [], **@held.fetch(:jobs) }

  def runs_on(branches) = @github = FakeCIAttempts.new(**world, runs: branches, names: ["trunk", *branches.keys])

  def trials = tried_in(@tried)

  def tried_in(runs) = Cutter::BuildCop::Followed.new(*followed, runs, branches).trials

  def branches = Cutter::BuildCop::TrialBranches.new(github)

  def followed = [Cutter::BuildCop::Branch, "ci.yml"]

  def decision
    @decision ||= Cutter::BuildCop::Branch.new("trunk", @held.fetch(:runs), trials, BuildCopClock::WAIT)
                                          .decision(github, clones)
  end

  def outputs = [decision.action, decision.commit, decision.run]
end
