# frozen_string_literal: true

require_relative "blame"
require_relative "standing"

module Cutter
  module BuildCop
    class Suspects
      def initialize(failure, commits)
        @failure = failure
        @commits = commits
      end

      def to_a = standing.to_a

      def revert = standing.revert_among(@failure.later)

      def alone
        commit, *others = to_a
        Blame.alone(commit, @failure.red_jobs.since, among: @commits) if commit && others.empty?
      end

      private

      def standing
        # A commit and the revert that follows it change nothing the run
        # tested, so neither broke the branch. A revert of that revert, or a
        # second revert of the commit, changes what the run tested.
        @standing ||= Standing.of(@commits, @failure.reverts)
      end
    end
  end
end
