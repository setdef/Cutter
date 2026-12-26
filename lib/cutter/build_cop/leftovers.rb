# frozen_string_literal: true

require_relative "earlier_runs"
require_relative "red_jobs"

module Cutter
  module BuildCop
    class Leftovers
      def initialize(guarded, github)
        @guarded = guarded
        @runs = guarded.runs
        @trials = guarded.trials
        @github = github
      end

      def trials
        # Most branches have none, and then this asks GitHub for no run's jobs.
        red = @runs.newest_red if @trials.any?
        pass = @runs.pass_before(red) if red
        red && pass ? @trials.left(judged(red, pass)) : []
      end

      private

      def judged(red, pass)
        # A job that the last passing run skipped was judged from an older run.
        runs = EarlierRuns.new(@guarded, red, @github).last_passes(failed(red), pass).map(&:first)
        [pass, *runs].map(&:commit).uniq.flat_map { [it, *@github.commits(it, red.commit).map(&:sha)] }
      end

      def failed(red) = RedJobs.new(red.failing(@github).jobs(@github).red).failed
    end
  end
end
