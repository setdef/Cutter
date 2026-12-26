# frozen_string_literal: true

require_relative "bisected"
require_relative "repeat"
require_relative "report"
require_relative "rerun_limit"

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
        return ended(report) if last.passes.failed_since(@failure.red_jobs.failed).any?

        run = @failure.run
        RerunLimit.spent?(run) ? ended(untold) : Repeat.new(@failure, [run], finding)
      end

      private

      def ended(report) = Bisected.new(report, @judge.branches)

      def last = @judge.tried(@found.commit.sha)

      def finding
        "B#{@found.bisecting.delete_prefix('b')} none that #{@failure.red_jobs.first_to}, not even the last, " \
          "#{@found.commit.short}"
      end

      def report
        Report.new(@failure, "#{finding}, and it failed on #{@failure.shown_branch} again after that, so the failure " \
                             "comes only there, and the build cop reverts nothing.")
      end

      def untold
        Report.new(@failure, "#{finding}, and since then GitHub canceled each rerun on #{@failure.shown_branch}, so " \
                             "the build cop can't tell whether the failure has ended, and reverts nothing.")
      end
    end
  end
end
