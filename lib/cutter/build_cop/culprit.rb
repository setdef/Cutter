# frozen_string_literal: true

require_relative "report"
require_relative "revert"
require_relative "revert_message"
require_relative "../series"
require_relative "verbatim"

module Cutter
  module BuildCop
    class Culprit
      def initialize(failure, blame)
        @failure = failure
        @blame = blame
        @commit = blame.commit
      end

      def decision
        refusal = @commit.refusal
        refusal ? refused(refusal) : by_files
      end

      private

      def by_files
        change = @failure.workflow_files.changed(@commit)
        change ? by_change(change) : revert { Revert.new(@failure, @blame, it) }
      end

      def by_change(change)
        return revert { Revert::WithApp.new(@failure, @blame, it, change) } if @failure.workflow_files.changeable?

        refused("it #{change}, and GitHub refuses a push made with the run's token that changes a workflow file")
      end

      def revert
        clone = @failure.clone
        conflicts = clone.revert(@commit.sha, RevertMessage.new(@commit, @failure).to_s)
        return yield(clone) if conflicts.empty?

        refused("its revert doesn't apply cleanly to #{@failure.shown_branch} as it stands: it conflicts in " \
                "#{Series.new(conflicts.map { Verbatim.new(it).to_s })}")
      end

      def refused(reason)
        Report.new(@failure, "#{@blame}, and the build cop doesn't revert it: #{reason}.", commit: @commit)
      end
    end
  end
end
