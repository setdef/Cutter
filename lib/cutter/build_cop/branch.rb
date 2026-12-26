# frozen_string_literal: true

require_relative "bisection"
require_relative "ci_run"
require_relative "failed_jobs"
require_relative "failure"
require_relative "judgment"
require_relative "leftovers"
require_relative "quiet"
require_relative "reach"
require_relative "report"
require_relative "run_list"
require_relative "tidied"
require_relative "untested"
require_relative "verbatim"

module Cutter
  module BuildCop
    class Branch
      # What the summary calls a run of the branch's workflow.
      LABEL = CIRun::LABEL
      # What it says of a branch with no red run.
      QUIET = Quiet
      # The step for a tip that none of the branch's runs tests.
      UNTESTED = Untested

      # @dynamic name, runs, trials, runner_wait
      attr_reader :name, :runs, :trials, :runner_wait

      def initialize(name, runs, trials, wait)
        @name = name
        @runs = RunList.new(runs)
        @trials = trials
        @runner_wait = wait
      end

      def decision(github, clones)
        step = step(github, clones)
        claim(github) if step.pending?
        step
      end

      def claim(github) = @trials.claim(self, github)

      def judge(failure) = failed_jobs(failure)&.decision || Report.new(failure, unbased)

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
        run&.failed? ? Judgment.new(Failure.new(self, run, github, clones)).decision : undisturbed(run, github)
      end

      def failed_jobs(failure) = @runs.pass_before(failure.run)&.then { FailedJobs.new(failure, failure.settle(it)) }

      def undisturbed(run, github)
        quiet = self.class::QUIET.new(@name)
        run ? Tidied.of(quiet.green(run), Leftovers.new(self, github).trials) : quiet.unread
      end

      def unbased
        "No earlier CI run on #{Verbatim.new(@name)} passed among the runs the build cop read, so it can't tell " \
          "which commits this run tested."
      end
    end
  end
end
