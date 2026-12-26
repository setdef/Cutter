# frozen_string_literal: true

require_relative "red_jobs"

module Cutter
  module BuildCop
    class TrialJobs
      # @dynamic red
      attr_reader :red

      def initialize(shown, wanted)
        @shown = shown
        @wanted = wanted
        # A run that passed, or whose every job GitHub skipped, has no red job,
        # which RedJobs.of would read as a run that never started.
        @red = shown.run.failed? ? RedJobs.of(shown.jobs.red) : RedJobs.new([])
      end

      def final?
        # A rerun of the failed jobs that is still due may run a job that GitHub
        # skipped for them. A run with no red job passed, or never started.
        @red.names.none? || (@shown.run.attempt.again? && failed.beyond(twice.names).none?)
      end

      def failed = @red.failed.among(wanted)

      def twice = @twice ||= @shown.twice(failed)

      def stranded = @red.stranded.among(wanted)

      def canceled = @red.canceled.among(wanted)

      def lacking
        # Only a job that wasn't in the branch's runs before is one that a commit
        # added. Any other may run on the branch alone.
        @shown.lacking(@wanted.added)
      end

      def unrun = [@red, @shown.passes, lacking].reduce(wanted) { |jobs, seen| jobs.beyond(seen.names) }

      private

      def wanted = @wanted.failed
    end
  end
end
