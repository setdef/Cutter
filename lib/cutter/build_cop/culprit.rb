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
        @failure.guarded.own.before(@failure, @blame) || alone
      end

      private

      def alone
        refusal = @commit.refusal
        refusal ? refused(refusal) : by_files
      end

      def by_files
        change = @failure.workflow_files.changed(@commit)
        change ? by_change(change) : revert { Revert.new(@failure, @blame, it) }
      end

      def by_change(change)
        # GitHub takes the push from the run's token where each workflow file
        # it changes is then as the tip of some branch has it.
        revert do |clone|
          Revert::OfWorkflow.new(@failure, @blame, clone, change) { past_refusal(clone, change, it) }
        end
      end

      def past_refusal(clone, change, refusal)
        return Revert::WithApp.new(@failure, @blame, clone, change) if @failure.workflow_files.changeable?

        refused("it #{change}, and the push of its revert needs a GitHub App: #{Verbatim.new(refusal)}")
      end

      def revert
        clone = @failure.clone
        conflicts = clone.revert(@commit.sha, RevertMessage.blaming(@blame, @failure).to_s)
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
