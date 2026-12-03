# frozen_string_literal: true

module Cutter
  module BuildCop
    class Later
      def initialize(message)
        @message = message
      end

      def to_s = @message

      def announce(step)
        step.warning(@message)
        0
      end
    end
  end
end
