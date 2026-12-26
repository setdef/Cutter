# frozen_string_literal: true

require_relative "repeat"
require_relative "unbranched"

module Cutter
  module BuildCop
    class Abreast < Repeat
      def initialize(failure, runs, why, again)
        super(failure, runs, why)
        @again = again
      end

      def summary
        said("#{why}, so the build cop runs the failed jobs of #{Series.new(runs.map(&:to_s))} again. At the same " \
             "time, to tell whether the failure began outside the repository, it #{@again}.")
      end

      def take(hands)
        # The earlier commit starts first, so that its jobs run while the
        # others do.
        @again.take(hands) { |trial| hands.bisect(trial) { Unbranched.new(failure, trial).instead(it) } } || super
      end
    end
  end
end
