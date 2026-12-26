# frozen_string_literal: true

require_relative "rerun"

module Cutter
  module BuildCop
    class Pair < Rerun
      def initialize(failure, again, why = "A failed job could be flaky")
        super(failure)
        @again = again
        @why = why
      end

      def summary
        said("#{@why}, so the build cop runs its failed jobs again: #{failure.red_jobs}. At the same time, to tell " \
             "whether the failure began outside the repository, it #{@again}.")
      end

      def take(hands)
        # The try starts first, so that its jobs run while the others do.
        problem = start(hands) { nil }
        rerun(hands) || problem
      end

      def start(hands, &) = @again.take(hands) { |trial| hands.try(trial, &) }

      def rerun(hands) = hands.rerun(failure.run)
    end
  end
end
