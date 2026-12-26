# frozen_string_literal: true

require_relative "job_list"
require_relative "passes"

module Cutter
  module BuildCop
    class Shown
      # @dynamic run
      attr_reader :run

      def initialize(run, github)
        @run = run
        @github = github
        @judging = run.attempt.number
      end

      def newer = @run.attempts - @judging

      def jobs = @jobs ||= attempt(@judging)

      def newest
        # An attempt that was canceled after the one that judges the run still
        # shows how some of its jobs ended.
        newer.zero? ? jobs : @newest ||= attempt(@run.attempts)
      end

      def attempts = @judging.downto(1).lazy.map { attempt(it) }

      def passes = Passes.new(newest.passed + jobs.passed)

      def ended(wanted) = JobList.new(newest.red + jobs.red).among(wanted).ended

      private

      def attempt(number) = @github.attempt_jobs(@run.id, number)
    end
  end
end
