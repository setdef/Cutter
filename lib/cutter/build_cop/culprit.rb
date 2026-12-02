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
        refusal = @commit.refusal || undoing || workflow_change
        refusal ? refused(refusal) : revert
      end

      private

      def undoing = ("it is a revert" if @failure.reverts.revert?(@commit))

      def workflow_change
        file = @failure.workflow_file(@commit)
        return unless file

        "it changes #{Verbatim.new(file)}, and GitHub refuses a push made with the run's token that changes a " \
          "workflow file"
      end

      def revert
        clone = @failure.clone
        conflicts = clone.revert(@commit.sha, RevertMessage.new(@commit, @failure).to_s)
        return Revert.new(@failure, @blame, clone) if conflicts.empty?

        refused("its revert doesn't apply cleanly to #{@failure.shown_branch} as it stands: it conflicts in " \
                "#{Series.new(conflicts.map { Verbatim.new(it).to_s })}")
      end

      def refused(reason)
        Report.new(@failure, "#{@blame}, and the build cop doesn't revert it: #{reason}.", commit: @commit)
      end
    end
  end
end
