# frozen_string_literal: true

require_relative "red_jobs"

module Cutter
  module BuildCop
    class Trial
      # The start of the name of each branch the build cop pushes to try a
      # commit.
      PREFIX = "bisect/"

      # @dynamic commit
      attr_reader :commit

      def initialize(commit, runs, branched:)
        @commit = commit
        @runs = runs
        @branched = branched
      end

      def branch = "#{PREFIX}#{@commit}"

      def short = @commit[0, 7].to_s

      def branched? = @branched

      def running = @runs.find { !it.ended? }

      def failing(github, jobs)
        return if running

        run = @runs.lazy.map { it.settled(github) }.find(&:counted?)
        # A job that ran on the branch and failed on the trial too says the
        # commit fails as the branch did.
        run&.failed? && jobs.shares?(RedJobs.new(run.red_jobs(github)))
      end
    end
  end
end
