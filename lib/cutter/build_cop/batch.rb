# frozen_string_literal: true

require_relative "bisect"
require_relative "blame"
require_relative "clear"
require_relative "culprit"
require_relative "report"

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

      def held_revert = @failure.later.find { |later| @commits.any? { later.reverts?(it) } }

      def held(revert)
        "#{@failure.run} failed, and #{@failure.branch} holds #{revert.short}, which reverts a commit it tested, " \
          "so the build cop leaves it alone."
      end

      def by_size
        return Report.new(@failure, "It tested no commit since #{@pass}, which passed.") if @commits.empty?
        return Culprit.new(@failure, alone).decision if @commits.one?

        Bisect.new(@failure, @commits)
      end

      def alone
        commit = @commits.first
        Blame.new(commit, "#{commit.short} is the only commit it tested since the last passing run")
      end
    end
  end
end
