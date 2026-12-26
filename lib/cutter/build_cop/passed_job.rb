# frozen_string_literal: true

module Cutter
  module BuildCop
    class PassedJob
      # @dynamic started
      attr_reader :started

      def initialize(name, started)
        @name = name
        @started = started
      end

      def to_s = @name
    end
  end
end
