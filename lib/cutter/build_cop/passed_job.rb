# frozen_string_literal: true

module Cutter
  module BuildCop
    class PassedJob
      # @dynamic started, id
      attr_reader :started, :id

      def initialize(name, started, id: 0)
        @name = name
        @started = started
        @id = id
      end

      def since?(time)
        # GitHub may give no time for a job, and then nothing shows the order.
        started = @started
        time && started ? time <= started : false
      end

      def by?(time)
        started = @started
        time && started ? started <= time : false
      end

      def to_s = @name
    end
  end
end
