# frozen_string_literal: true

require_relative "bisected"
require_relative "blame"
require_relative "culprit"
require_relative "report"

module Cutter
  module BuildCop
    class Found
      def initialize(failure, suspects, culprit)
        @failure = failure
        @suspects = suspects
        @culprit = culprit
      end

      def parent = @culprit.parent

      def blamed(branches) = Bisected.new(Culprit.new(@failure, Blame.new(@culprit, finding)).decision, branches)

      def parent_fails(branches)
        Bisected.new(Report.new(@failure, "B#{finding.delete_prefix('b')}, and its parent, #{parent[0, 7]}, fails " \
                                          "them too, so the break came from before it, or from outside the code, " \
                                          "and the build cop reverts nothing.", commit: @culprit), branches)
      end

      def unrepeated(branches)
        Bisected.new(Report.new(@failure, "B#{bisecting.delete_prefix('b')} none that #{@failure.red_jobs.first_to}, " \
                                          "not even the last, #{@culprit.short}, so the failure comes from outside " \
                                          "the code, or only on #{@failure.shown_branch}, and the build cop reverts " \
                                          "nothing."), branches)
      end

      private

      def finding
        "#{bisecting} that #{@culprit.short} is the first that #{@failure.red_jobs.first_to}"
      end

      def bisecting = "bisecting the #{@suspects.size} commits it tested since the last passing run found"
    end
  end
end
