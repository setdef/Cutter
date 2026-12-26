# frozen_string_literal: true

require_relative "alone"
require_relative "culprit"
require_relative "blame"
require_relative "pair"
require_relative "reach"
require_relative "retrial"

module Cutter
  module BuildCop
    class Sole
      def initialize(failure, blame, before)
        @failure = failure
        @blame = blame
        @before = before
      end

      def decision
        # No try repeats a run that never started, so that run alone judges
        # its commit.
        return Culprit.new(@failure, @blame).decision unless @failure.red_jobs.started?

        alone = Alone.new(@failure, @blame, trial)
        reached ? Retrial.new(@failure, alone, tried).decision : alone.steps.untried
      end

      def beside(rerun) = reached && !tried.going? ? Pair.new(@failure, tried.again(@failure.red_jobs.failed)) : rerun

      private

      def trials = @failure.guarded.trials

      def tried = @tried ||= @failure.tried(trial)

      def trial = @trial ||= (reached || trials).of(@before)

      def reached
        # GitHub refuses the run's token a branch at a commit before one that
        # changes a workflow file.
        @reached ||= Reach.new(@failure.workflow_files, [@blame.commit, *@failure.later]).trials(trials)
      end
    end
  end
end
