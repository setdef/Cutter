# frozen_string_literal: true

require_relative "bisection"
require_relative "report"

module Cutter
  module BuildCop
    class Unbranchable
      def initialize(failure, suspects, trials)
        @failure = failure
        @suspects = suspects
        @trials = trials
      end

      def decision
        why = refusal
        return bisected(@trials) unless why
        return bisected(@trials.with_app) if @failure.workflow_files.changeable?

        Report.new(@failure, why)
      end

      private

      def bisected(trials) = Bisection.new(@failure, @suspects, trials).decision

      def refusal
        # The first commit that changes a workflow file is enough, so the
        # build cop asks for no more commits' files than it needs.
        (@suspects + @failure.later).each do |commit|
          change = @failure.workflow_files.changed(commit)
          return refused(commit, change) if change
        end
        nil
      end

      def refused(commit, change)
        "It tested #{@suspects.size} commits since the last passing run, and #{commit.short} #{change}, so a " \
          "`bisect/` branch at a commit before it would hold a workflow file that #{@failure.shown_branch} " \
          "doesn't, and GitHub refuses to make such a branch with the run's token. The build cop doesn't bisect them."
      end
    end
  end
end
