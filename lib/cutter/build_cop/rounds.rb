# frozen_string_literal: true

require_relative "passes"
require_relative "reruns"

module Cutter
  module BuildCop
    class Rounds
      # The attempts a job gets at the commit before, once it has passed there,
      # to run beside the commit's.
      LIMIT = Reruns::ATTEMPTS

      def initialize(shown, wanted)
        @shown = shown
        @wanted = wanted
      end

      def over? = @shown.newer + started.uniq.first(LIMIT).size >= LIMIT

      private

      def started
        # A job that an attempt didn't run again has the times of the attempt
        # that ran it, so each time is one pass.
        passes = @shown.attempts.map { Passes.new(it.passed).of(@wanted) }
        passes.take_while(&:itself).compact.map(&:started)
      end
    end
  end
end
