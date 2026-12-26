# frozen_string_literal: true

require_relative "decision"
require_relative "unbranched"

module Cutter
  module BuildCop
    class Bisect < Decision
      def initialize(failure, commits, trial, child)
        super(failure)
        @commits = commits
        @trial = trial
        @child = child
      end

      def action = "bisect"

      def pending? = true

      def summary
        shorts = @commits.map(&:short)
        branch = @trial.branch
        jobs = failure.red_jobs
        said("It tested #{shorts.size} commits #{jobs.since}, from #{shorts.first} to #{shorts.last}, and one of " \
             "them broke #{failure.shown_branch}. To find it, the build cop pushes #{branch.shown} and starts CI " \
             "there, to judge #{branch.short} by #{jobs.judging}.#{beside_it}#{branch.caveat}")
      end

      def take(hands)
        # The try starts first, so that its jobs run while the others do.
        child = @child
        hands.bisect(@trial) { Unbranched.new(failure, @trial).instead(it) } || (hands.rerun(child) if child)
      end

      private

      def beside_it
        " At the same time, it runs the failed jobs of #{@child} again, at the commit after it." if @child
      end
    end
  end
end
