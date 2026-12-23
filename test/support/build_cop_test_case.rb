# frozen_string_literal: true

require "digest"
require "cutter/build_cop/attempt"
require "cutter/build_cop/branch"
require "cutter/build_cop/ci_run"
require "cutter/build_cop/commit"
require "cutter/build_cop/red_job"
require "cutter/build_cop/trials"
require "support/build_cop_clock"
require "support/fake_ci_attempts"
require "support/fake_clones"
require "support/held_failures"

class BuildCopTestCase < Minitest::Test
  include HeldFailures

  PAGE = "https://github.com/acme/invoice/actions/runs"
  TEST = Cutter::BuildCop::RedJob.new("test", runner: true)

  def self.commit(name, message = "feat: #{name}", parents: 1)
    Cutter::BuildCop::Commit.new(sha: Digest::SHA1.hexdigest(name), message:, parents: Array.new(parents, "0" * 40))
  end

  def self.ci_run(id, commit, conclusion) = attempted(id, commit, Cutter::BuildCop::Attempt.new(1, conclusion))

  def self.again(id, commit, conclusion) = attempted(id, commit, Cutter::BuildCop::Attempt.new(2, conclusion))

  def self.attempted(id, commit, attempt)
    Cutter::BuildCop::CIRun.new(id:, commit: commit.sha, attempt:, created: BuildCopClock::CREATED,
                                url: "#{PAGE}/#{id}")
  end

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

  def commit(...) = self.class.commit(...)

  def ci_run(...) = self.class.ci_run(...)

  def again(...) = self.class.again(...)

  def attempted(...) = self.class.attempted(...)

  def hold(**held) = @held.merge!(held)

  def github = @github ||= FakeCIAttempts.new(**@held, runs: { "trunk" => @held.fetch(:runs) })

  def runs_on(branches) = @github = FakeCIAttempts.new(**@held, runs: branches)

  def trials = Cutter::BuildCop::Trials.new({}, github)

  def decision
    @decision ||= Cutter::BuildCop::Branch.new("trunk", @held.fetch(:runs), trials, BuildCopClock::WAIT)
                                          .decision(github, clones)
  end

  def outputs = [decision.action, decision.commit, decision.run]
end
