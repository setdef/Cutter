# frozen_string_literal: true

require_relative "../branch_commits"
require_relative "../series"
require_relative "blame"
require_relative "held_revert"
require_relative "report"
require_relative "take_back"

module Cutter
  module BuildCop
    class OwnCommit
      def initialize(failure, github)
        @failure = failure
        @github = github
      end

      def decision
        # Only the run that made the commit tested it.
        later = BranchCommits.new(@failure.later)
        commit = later.made_by("/runs/#{@failure.run.id} ") or return
        revert = later.revert_of(commit.sha)
        revert ? HeldRevert.new(@failure, revert).decision : taken_back(commit, commit.released_tags.to_a)
      end

      private

      def taken_back(commit, tags)
        # The tag of a version that is out stays, and so does its commit.
        return if @github.tags.keys.intersect?(tags)

        step = TakeBack.new(@failure, commit, Series.new(tags).to_s, @failure.clone)
        conflicts = step.conflicts
        conflicts.empty? ? step : Report.new(@failure, step.conflicting(conflicts), commit:)
      end
    end
  end
end
