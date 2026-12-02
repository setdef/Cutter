# frozen_string_literal: true

require_relative "report"
require_relative "verbatim"

module Cutter
  module BuildCop
    class Unbranchable
      def initialize(failure, suspects)
        @failure = failure
        @suspects = suspects
      end

      def decision
        commit, file = (@suspects + @failure.later).lazy.filter_map { |each| changed(each) }.first
        Report.new(@failure, refusal(commit, file)) if commit && file
      end

      private

      def changed(commit) = @failure.workflow_files.changed(commit)&.then { [commit, it] }

      def refusal(commit, file)
        "It tested #{@suspects.size} commits since the last passing run, and #{commit.short} changes " \
          "#{Verbatim.new(file)}, so a `bisect/` branch at a commit before it would hold a workflow file that " \
          "#{@failure.shown_branch} doesn't, and GitHub refuses to make such a branch with the run's token. The " \
          "build cop doesn't bisect them."
      end
    end
  end
end
