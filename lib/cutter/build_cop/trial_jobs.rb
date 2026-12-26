# frozen_string_literal: true

require_relative "red_jobs"

module Cutter
  module BuildCop
    class TrialJobs
      # @dynamic red
      attr_reader :red

      def initialize(shown, wanted)
        @shown = shown
        @run = shown.run
        @wanted = wanted.failed
        # A run that passed, or whose every job GitHub skipped, has no red job,
        # which RedJobs.of would read as a run that never started.
        @red = @run.failed? ? RedJobs.of(shown.jobs.red) : RedJobs.new([])
      end

      def started? = @red.started?

      def final?
        # A rerun of the failed jobs that is still due may run a job that GitHub
        # skipped for them.
        !@run.failed? || !started? || (@run.rerun? && failed.beyond(twice.names).none?)
      end

      def failed = @red.failed.among(@wanted)

      def failed? = failed.any?

      def twice = @twice ||= @shown.twice(failed)

      def stranded = @red.stranded.among(@wanted)

      def canceled = @red.canceled.among(@wanted)

      def unrun = @wanted.beyond([*@red.names, *@shown.passes.names])
    end
  end
end
