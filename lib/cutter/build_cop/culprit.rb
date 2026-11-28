# frozen_string_literal: true

require_relative "report"
require_relative "revert"
require_relative "revert_message"
require_relative "../series"

module Cutter
  module BuildCop
    class Culprit
      # Matches the path of a workflow file, which GitHub refuses a push made
      # with the run's token to change.
      WORKFLOWS = %r{\A\.github/workflows/}

      def initialize(failure, commit)
        @failure = failure
        @commit = commit
      end

      def decision
        refusal = @commit.refusal || workflow_change
        refusal ? refused(refusal) : revert
      end

      private

      def workflow_change
        file = @failure.changed_files(@commit).find { WORKFLOWS.match?(it) }
        "it changes #{file}, and GitHub refuses a push made with the run's token that changes a workflow file" if file
      end

      def revert
        clone = @failure.clone
        conflicts = clone.revert(@commit.sha, RevertMessage.new(@commit, @failure).to_s)
        return Revert.new(@failure, @commit, clone) if conflicts.empty?

        refused("its revert doesn't apply cleanly to #{@failure.branch} as it stands: it conflicts in " \
                "#{Series.new(conflicts)}")
      end

      def refused(reason)
        Report.new(@failure, "#{@commit.short} is the only commit it tested since the last passing run, and the " \
                             "build cop doesn't revert it: #{reason}.", commit: @commit)
      end
    end
  end
end
