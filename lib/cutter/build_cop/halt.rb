# frozen_string_literal: true

require_relative "setup_stops"
require_relative "verbatim"

module Cutter
  module BuildCop
    class Halt
      NOTHING = { action: "none", commit: "", run: "" }.freeze

      def initialize(step, stops)
        @step = step
        @stops = stops
      end

      def starting(token, setup)
        # With no token, no issue can be filed either, so the run fails.
        return stop(token) if token
        return stopped(setup) if setup

        yield
      end

      def quiet(summary)
        @step.output(NOTHING)
        @step.summarize(summary)
        # The run got past the requests every run makes.
        @stops.passed(0)
      end

      def refused(message) = @stops.refused(message, stop(message))

      def stopped(message) = @stops.stopped(message, stop(message))

      def stop(message)
        @step.error(message)
        report(message, 1)
      end

      def later(message)
        @step.warning(message)
        report(message, 0)
      end

      private

      def report(message, status)
        @step.output(NOTHING)
        @step.summarize(Verbatim.new(message).to_s)
        status
      end
    end
  end
end
