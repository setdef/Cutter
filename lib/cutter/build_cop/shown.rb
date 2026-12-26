# frozen_string_literal: true

require_relative "history"
require_relative "job_list"
require_relative "listing"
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

      def jobs = @jobs ||= attempt(@judging)

      def newest
        # An attempt that was canceled after the one that judges the run still
        # shows how some of its jobs ended.
        latest = @run.attempts
        latest == @judging ? jobs : @newest ||= attempt(latest)
      end

      def passes = Passes.new(newest.passed + jobs.passed)

      def told? = @run.attempt.told?

      def tells?(wanted) = told? || passes.first_of(wanted)

      def lacking(list) = Listing.new(jobs).lacking(list)

      def twice(list) = History.new(@run, @github).twice(list)

      def ended(names) = JobList.new(newest.red + jobs.red).named(names).ended

      private

      def attempt(number) = @github.attempt_jobs(@run.id, number)
    end
  end
end
