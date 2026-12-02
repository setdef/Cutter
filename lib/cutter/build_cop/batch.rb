# frozen_string_literal: true

require_relative "blame"
require_relative "clear"
require_relative "culprit"
require_relative "report"
require_relative "standing"

module Cutter
  module BuildCop
    class Batch
      def initialize(failure, commits, pass)
        @failure = failure
        @commits = commits
        @pass = pass
      end

      def decision
        revert = held_revert
        revert ? Clear.new(@failure.branch, held(revert)) : by_size
      end

      private

      def suspects
        # A commit and the revert that follows it change nothing the run
        # tested, so neither broke the branch. A revert of that revert, or a
        # second revert of the commit, changes what the run tested.
        @suspects ||= @commits.reduce(Standing.new) { |standing, commit| standing.after(commit) }.to_a
      end

      def held_revert = @failure.later.find { |later| suspects.any? { later.reverts?(it) } }

      def held(revert)
        "#{@failure.run} failed, and #{@failure.shown_branch} holds #{revert.short}, which reverts a commit it " \
          "tested, so the build cop leaves it alone."
      end

      def by_size
        culprit, *others = suspects
        return Report.new(@failure, none) unless culprit
        return Culprit.new(@failure, alone(culprit)).decision if others.empty?

        @failure.several(suspects)
      end

      def none
        return "It tested no commit since #{@pass}, which passed." if @commits.empty?

        "The commits it tested since #{@pass}, which passed, undo one another."
      end

      def alone(commit)
        set_aside = " that none of the others undoes" unless suspects.size == @commits.size
        Blame.new(commit, "#{commit.short} is the only commit it tested since the last passing run#{set_aside}")
      end
    end
  end
end
