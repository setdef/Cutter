# frozen_string_literal: true

module Cutter
  module BuildCop
    class Fault
      def initialize(shown, jobs)
        @shown = shown
        @jobs = jobs
      end

      def to_s
        run = @shown.run
        return "fails #{@jobs.failed} too in #{run}" if failed?

        "doesn't get as far as #{@jobs.unpassed} in #{run}, where #{barrier}"
      end

      def ended = @shown.ended((failed? ? @jobs.failed : red).names)

      private

      def failed? = @jobs.failed.any?

      def red = @jobs.red

      def barrier = red.started? ? "#{red} didn't pass" : "CI never started"
    end
  end
end
