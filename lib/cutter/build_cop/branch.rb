# frozen_string_literal: true

require_relative "bisection"
require_relative "ci_run"
require_relative "failed_jobs"
require_relative "failure"
require_relative "green_branch"
require_relative "judgment"
require_relative "own_commit"
require_relative "quiet"
require_relative "reach"
require_relative "run_list"
require_relative "unbased"
require_relative "untested"

module Cutter
  module BuildCop
    class Branch
      # What the summary calls a run of the branch's workflow.
      LABEL = CIRun::LABEL
      # What it says of a branch with no red run.
      QUIET = Quiet
      # The step for a tip that none of the branch's runs tests.
      UNTESTED = Untested

      # What judges Cutter's commits for releases there.
      OWN = OwnCommit

      # @dynamic name, runs, trials, runner_wait, own
      attr_reader :name, :runs, :trials, :runner_wait, :own

      def initialize(name, runs, trials, wait)
        @name = name
        @runs = RunList.new(runs)
        @trials = trials
        @runner_wait = wait
      end

      def decision(github, clones)
        @own ||= self.class::OWN.new(self, github, clones)
        step = own.first { step(github, clones) }
        claim(github) if step.pending?
        step
      end

      def quiet = self.class::QUIET.new(@name)

      def claim(github) = @trials.claim(self, github)

      def judge(failure) = (failed_jobs(failure) || Unbased.new(failure)).decision

      def settle(run, github) = run.settled(github, self.class::LABEL)

      def several(failure, suspects)
        Bisection.new(failure, suspects, Reach.of(failure, suspects).trials(@trials)).decision
      end

      private

      def step(github, clones)
        # A run GitHub canceled, as it does a waiting run that a newer push
        # replaced, neither passed nor failed, so its commits belong to the
        # next run that did.
        run = @runs.newest { settle(it, github) }
        return quiet.unread unless run

        return GreenBranch.new(self, run, github, clones).decision unless run.failed?

        Judgment.new(Failure.new(self, run, github, clones)).decision
      end

      def failed_jobs(failure) = @runs.pass_before(failure.run)&.then { FailedJobs.new(failure, failure.settle(it)) }
    end
  end
end
