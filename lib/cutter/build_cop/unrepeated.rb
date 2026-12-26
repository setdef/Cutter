# frozen_string_literal: true

require_relative "bisected"
require_relative "repeat"
require_relative "report"

module Cutter
  module BuildCop
    class Unrepeated
      def initialize(failure, found, judge)
        @failure = failure
        @found = found
        @judge = judge
      end

      def decision
        # The branch's run may have failed before the failure ended, and it
        # tells one that has ended from one that comes only on the branch.
        lasts = @failure.red_jobs.failed.outlasting(last.passes).any?
        lasts ? Bisected.new(report, @judge.branches) : Repeat.new(@failure, [@failure.run], finding)
      end

      private

      def last = @judge.tried(@found.commit.sha)

      def finding
        "B#{@found.bisecting.delete_prefix('b')} none that #{@failure.red_jobs.first_to}, not even the last, " \
          "#{@found.commit.short}"
      end

      def report
        Report.new(@failure, "#{finding}, and it failed on #{@failure.shown_branch} again after that, so the failure " \
                             "comes only there, and the build cop reverts nothing.")
      end
    end
  end
end
