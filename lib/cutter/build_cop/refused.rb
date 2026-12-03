# frozen_string_literal: true

module Cutter
  module BuildCop
    class Refused
      def initialize(message)
        @message = message
      end

      def to_s = @message

      def announce(step)
        step.error(@message)
        1
      end
    end
  end
end
