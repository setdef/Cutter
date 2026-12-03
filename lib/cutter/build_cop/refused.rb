# frozen_string_literal: true

module Cutter
  module BuildCop
    class Refused
      # What a refusal that every run gets says is left for a person.
      SAME = "a later run gets the same answer until you put your setup right"

      def initialize(message)
        @message = message
      end

      def to_s = @message

      def announce(step)
        step.error(@message)
        1
      end

      def left? = true
    end
  end
end
