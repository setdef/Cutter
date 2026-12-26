# frozen_string_literal: true

require "forwardable"
require "cutter/build_cop/branch"
require "cutter/build_cop/followed"
require "cutter/build_cop/red_job"
require "support/build_cop_clock"
require "support/ci_records"
require "support/fake_ci_attempts"
require "support/fake_clones"
require "support/held_failures"

class BuildCopTestCase < Minitest::Test
  extend Forwardable
  include HeldFailures

  singleton_class.extend(Forwardable)
  singleton_class.def_delegators(:CIRecords, *CIRecords::MADE)
  def_delegators(:CIRecords, *CIRecords::MADE)
  PAGE = CIRecords::PAGE

  TEST = Cutter::BuildCop::RedJob.new("test")

  # Trunk passed on the first commit, and failed on the second, twice.
  PASSED = commit("reads CSV")
  BROKE = commit("writes CSV")
  RUNS = [again(2, BROKE, "failure"), ci_run(1, PASSED, "success")].freeze

  def initialize(name)
    super
    @held = { runs: RUNS, jobs: { 2 => [TEST] }, trunk: [PASSED, BROKE], files: {} }
    @clones = FakeClones.new
  end

  private

  attr_reader :clones, :held

  def hold(**held) = @held.merge!(held)

  def github = @github ||= FakeCIAttempts.new(**@held, runs: { "trunk" => @held.fetch(:runs) })

  def runs_on(branches) = @github = FakeCIAttempts.new(**@held, runs: branches)

  def trials = tried_in({})

  def tried_in(runs) = Cutter::BuildCop::Followed.new(Cutter::BuildCop::Branch, "ci.yml", runs).trials(github)

  def decision
    @decision ||= Cutter::BuildCop::Branch.new("trunk", @held.fetch(:runs), trials, BuildCopClock::WAIT)
                                          .decision(github, clones)
  end

  def outputs = [decision.action, decision.commit, decision.run]
end
