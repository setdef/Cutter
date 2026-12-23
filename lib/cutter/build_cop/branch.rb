# frozen_string_literal: true

require_relative "batch"
require_relative "ci_run"
require_relative "clear"
require_relative "failure"
require_relative "report"
require_relative "unbranchable"
require_relative "untested"
require_relative "verbatim"

module Cutter
  module BuildCop
    class Branch
      # What the summary calls a run of the branch's workflow.
      LABEL = CIRun::LABEL
      # The step for a tip that none of the branch's runs tests.
      UNTESTED = Untested

      # @dynamic name, runs, runner_wait
      attr_reader :name, :runs, :runner_wait

      def initialize(name, runs, trials, wait)
        @name = name
        @runs = runs
        @trials = trials
        @runner_wait = wait
      end

      def decision(github, clones)
        # A run GitHub canceled, as it does a waiting run that a newer push
        # replaced, neither passed nor failed, so its commits belong to the
        # next run that did.
        run = @runs.lazy.map { settle(it, github) }.find(&:counted?)
        return Clear.new(@name, quiet(run)) unless run&.failed?

        Failure.new(self, run, github, clones).decision
      end

      def judge(failure)
        pass = pass_before(failure.run)
        return Report.new(failure, unbased) unless pass

        Batch.new(failure, failure.since(pass.commit), pass).decision
      end

      def settle(run, github) = run.settled(github, self.class::LABEL)

      def several(failure, suspects) = Unbranchable.new(failure, suspects, @trials).decision

      private

      def older(run) = @runs.drop_while { it.id != run.id }

      def pass_before(run) = older(run).find(&:passed?)

      def shown = Verbatim.new(@name)

      def unbased
        "No earlier CI run on #{shown} passed among the runs the build cop read, so it can't tell which commits " \
          "this run tested."
      end

      def quiet(run)
        branch = shown
        return "no CI run on #{branch} passed or failed among the runs the build cop read." unless run

        "#{branch} is green: #{run} passed on #{run.commit[0, 7]}, so there is nothing to do."
      end
    end
  end
end
