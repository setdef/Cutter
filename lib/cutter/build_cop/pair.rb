# frozen_string_literal: true

require_relative "rerun"

module Cutter
  module BuildCop
    class Pair < Rerun
      def initialize(failure, trial, why = "A failed job could be flaky")
        super(failure)
        @trial = trial
        @why = why
      end

      def summary
        branch = @trial.branch
        said("#{@why}, so the build cop runs its failed jobs again: #{failure.red_jobs}. At the same time, to tell " \
             "whether the failure began outside the repository, it tries the commit before, #{branch.short}: it " \
             "pushes #{branch.shown} and starts the workflow there.")
      end

      def take(hands) = both(hands) { nil }

      def both(hands, &)
        # The try starts first, so that its jobs run while the others do.
        problem = hands.try(@trial, &)
        hands.rerun(failure.run) || problem
      end
    end
  end
end
