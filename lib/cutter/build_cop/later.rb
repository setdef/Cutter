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

      def left? = false

      class Raced < Later
        def left?
          # The step's work didn't happen, though a later run decides again.
          true
        end
      end
    end
  end
end
