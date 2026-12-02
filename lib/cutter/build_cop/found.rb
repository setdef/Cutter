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

      def blamed = cleaned(Culprit.new(@failure, Blame.new(@culprit, finding)).decision)

      def parent_fails(parent)
        cleaned(Report.new(@failure, "B#{finding.delete_prefix('b')}, and its parent, #{parent.short}, fails them " \
                                     "too, so the break came from before it, or from outside the code, and the " \
                                     "build cop reverts nothing.", commit: @culprit))
      end

      private

      def cleaned(decision)
        Bisected.new(decision, @failure.trials.branched([*@suspects.map(&:sha), @suspects.fetch(0).parent]))
      end

      def finding
        "bisecting the #{@suspects.size} commits it tested since the last passing run found that #{@culprit.short} " \
          "is the first that fails #{@failure.red_jobs}"
      end
    end
  end
end
