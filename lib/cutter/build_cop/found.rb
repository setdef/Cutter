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

      def parent_fails(parent, branches)
        Bisected.new(Report.new(@failure, "B#{finding.delete_prefix('b')}, and its parent, #{parent.short}, fails " \
                                          "them too, so the break came from before it, or from outside the code, " \
                                          "and the build cop reverts nothing.", commit: @culprit), branches)
      end

      private

      def finding
        "bisecting the #{@suspects.size} commits it tested since the last passing run found that #{@culprit.short} " \
          "is the first that #{@failure.red_jobs.first_to}"
      end
    end
  end
end
