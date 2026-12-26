# frozen_string_literal: true

require "cutter/build_cop/live"
require "cutter/build_cop/workflows"
require "support/build_cop_test_case"
require "support/fake_clones"
require "support/trial_runs"

class BisectedBatch
  # The build cop's runs against a batch of commits that trunk's CI tested in
  # one run, whose commits from the `first_bad`th on fail, as does the parent
  # of the first when `first_bad` is -1. Each run of the build cop takes its
  # step, and the CI run that step starts ends before the next run, until a
  # run takes a step that is not a trial.
  PASSED = BuildCopTestCase::PASSED

  def initialize(suspects, first_bad)
    @suspects = suspects
    @trials = TrialRuns.new(suspects, first_bad)
  end

  def play
    # Returns the step that ends the bisection, and how many commits it tried.
    loop do
      world = FakeCIAttempts.new(runs: { "trunk" => runs }, jobs: @trials.jobs, passed: @trials.passed,
                                 trunk: [PASSED, *@suspects])
      step = decide(world)
      return [step, @trials.size] unless step.action == "bisect"

      try(step, world)
    end
  end

  private

  def runs = [BuildCopTestCase.again(2, @suspects.last, "failure"), BuildCopTestCase.ci_run(1, PASSED, "success")]

  def decide(world)
    trials = Cutter::BuildCop::Followed.new(Cutter::BuildCop::Branch, "ci.yml", @trials.by_branch,
                                            Cutter::BuildCop::TrialBranches.new(world)).trials
    Cutter::BuildCop::Branch.new("trunk", runs, trials, BuildCopClock::WAIT).decision(world, FakeClones.new)
  end

  def try(step, world)
    step.take(Cutter::BuildCop::Live.new(world, Cutter::BuildCop::Workflows.new("ci.yml", nil), :app))
    @trials.end_run_of(world.changes.grep(FakeCI::Created).fetch(0).commit)
  end
end
