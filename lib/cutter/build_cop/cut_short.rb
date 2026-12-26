# frozen_string_literal: true

require_relative "rerun_limit"

module Cutter
  module BuildCop
    class CutShort
      def initialize(jobs)
        @jobs = jobs
        # A rerun in which the job was canceled shows as little as a rerun that
        # was canceled, so the run gets as many attempts.
        @attempts = RerunLimit::ATTEMPTS
      end

      def any? = @jobs.any?

      def over?(run) = run.attempts >= @attempts

      def limits = "until the run has #{@attempts} attempts"

      def to_s = "GitHub canceled its job #{@jobs}"
    end
  end
end
