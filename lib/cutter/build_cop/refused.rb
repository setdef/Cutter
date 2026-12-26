# frozen_string_literal: true

require_relative "../github/error"

module Cutter
  module BuildCop
    class Refused
      # What a refusal that every run gets says is left for a person.
      SAME = "a later run gets the same answer until you put your setup right"

      def self.app(error)
        # GitHub refuses the App in every run until a person puts it right, and
        # another refusal of a try only leaves a commit untried.
        new("#{error}; #{SAME}") if error.is_a?(GitHub::AppRejected)
      end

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
