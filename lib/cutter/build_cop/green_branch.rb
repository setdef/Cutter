# frozen_string_literal: true

require_relative "../branch_commits"
require_relative "leftovers"
require_relative "number_at_fault"
require_relative "tidied"

module Cutter
  module BuildCop
    class GreenBranch
      def initialize(guarded, run, github)
        @guarded = guarded
        @run = run
        @github = github
      end

      def decision
        fault || Tidied.of(@guarded.quiet.green(@run), Leftovers.new(@guarded, @github).trials)
      end

      private

      def fault
        red = @guarded.runs.older(@run).first
        return unless red&.red?

        commits = commits_since(red)
        taken = commits.taken_back
        # Once anybody pushes, there is a run that tries again.
        NumberAtFault.new(@guarded.name, red, taken) if commits.first&.sha == @run.commit && taken.any?
      end

      def commits_since(red) = BranchCommits.new(@github.commits(red.commit, @guarded.name).reverse)
    end
  end
end
