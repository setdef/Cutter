# frozen_string_literal: true

module Cutter
  module BuildCop
    class Judge
      def initialize(failure, suspects, trials)
        @failure = failure
        @suspects = suspects
        @trials = trials
      end

      def step(commit, **steps)
        tried = @failure.tried(@trials.of(commit))
        steps.fetch(tried.verdict) { return tried.pending(@failure, @suspects) }.call
      end

      def branches = @trials.branched(@suspects)
    end
  end
end
