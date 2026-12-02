# frozen_string_literal: true

require_relative "bisection"
require_relative "blame"
require_relative "clear"
require_relative "culprit"
require_relative "report"
require_relative "unbranchable"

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
        # A commit the batch also reverts, and its revert, change nothing the
        # run tested, so neither broke the branch.
        @suspects ||= @commits.reject { |commit| @commits.any? { commit.paired?(it) } }
      end

      def held_revert = @failure.later.find { |later| suspects.any? { later.reverts?(it) } }

      def held(revert)
        "#{@failure.run} failed, and #{@failure.branch} holds #{revert.short}, which reverts a commit it tested, " \
          "so the build cop leaves it alone."
      end

      def by_size
        culprit, *others = suspects
        return Report.new(@failure, none) unless culprit
        return Culprit.new(@failure, alone(culprit)).decision if others.empty?

        Unbranchable.new(@failure, suspects).decision || Bisection.new(@failure, suspects).decision
      end

      def none
        return "It tested no commit since #{@pass}, which passed." if @commits.empty?

        "Each commit it tested since #{@pass}, which passed, is a revert or reverted."
      end

      def alone(commit)
        set_aside = " that isn't a revert or reverted" unless suspects.size == @commits.size
        Blame.new(commit, "#{commit.short} is the only commit it tested since the last passing run#{set_aside}")
      end
    end
  end
end
