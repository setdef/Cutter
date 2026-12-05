# frozen_string_literal: true

module Cutter
  module BuildCop
    class NeverStarted < RedJobs
      def initialize
        super([])
      end

      def started? = false

      def outcome = "never started"

      def again = "It has no jobs to run again"

      def judging = "whether CI starts there"

      def first_to = "leaves CI unable to start"

      def listed(url) = "CI never started, in #{url}.\n"
    end
  end
end
