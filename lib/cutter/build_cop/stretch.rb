# frozen_string_literal: true

module Cutter
  module BuildCop
    class Stretch
      # @dynamic started, ended
      attr_reader :started, :ended

      def initialize(started, ended)
        @started = started
        @ended = ended
      end

      def beside?(other)
        # GitHub may give no time for a job, and then nothing shows that it ran
        # beside another.
        starts = [@started, other.started].compact
        ends = [@ended, other.ended].compact
        [starts, ends].all? { it.size == 2 } && starts.max < ends.min
      end
    end
  end
end
