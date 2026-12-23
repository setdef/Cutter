# frozen_string_literal: true

module Cutter
  module BuildCop
    class RunnerWait
      # Seconds from a run's creation. An age, not a count of attempts: an
      # attempt ends when GitHub gives up on a job, so attempts are spaced by
      # how long that takes.
      AGE = 24 * 3600
      # GitHub runs a workflow run again at most 50 times.
      RERUNS = 50
      LIMITS = "until the run is #{AGE / 3600} hours old, or has had the #{RERUNS} reruns GitHub allows".freeze

      def initialize(now)
        @cutoff = now - AGE
        @last_attempt = 1 + RERUNS
      end

      def over?(run) = run.created <= @cutoff || run.attempts >= @last_attempt
    end
  end
end
