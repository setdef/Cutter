# frozen_string_literal: true

require_relative "runner_wait"

module Cutter
  module BuildCop
    class Unplaced
      def initialize(jobs, wait)
        @jobs = jobs
        @wait = wait
      end

      def any? = @jobs.any?

      def over?(run) = @wait.over?(run)

      def limits = RunnerWait::LIMITS

      def to_s = "Its job #{@jobs} never got a runner"
    end
  end
end
