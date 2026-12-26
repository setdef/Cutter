# frozen_string_literal: true

require "cutter/build_cop/per_push_branch"
require "support/build_cop_test_case"

class PerPushTestCase < BuildCopTestCase
  # The per-push workflow's runs on trunk: it passed on PASSED, and the run
  # of BROKE, the commit after it, failed twice.
  BEFORE = commit("reads YAML")

  def initialize(name)
    super
    hold(trunk: [BEFORE, PASSED, BROKE], jobs: { 12 => [TEST] })
    pushes(again(12, BROKE, "failure"), ci_run(11, PASSED, "success"))
    tries(PASSED)
  end

  private

  def pushes(*runs) = @pushes = runs

  def tries(commit)
    # The per-push workflow passed on the commit's `bisect/` branch.
    @tried = { "bisect/#{commit.sha}" => [ci_run(19, commit, "success")] }
  end

  def jobs = { 10 => [], 11 => [], 19 => [], **super }

  def followed = [Cutter::BuildCop::PerPushBranch, "per-push.yml"]

  def decision
    @decision ||= Cutter::BuildCop::PerPushBranch.new("trunk", @pushes, trials, BuildCopClock::WAIT)
                                                 .decision(github, clones)
  end
end
