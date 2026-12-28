# frozen_string_literal: true

require_relative "../branch_commits"
require_relative "leftovers"
require_relative "maker"
require_relative "number_at_fault"
require_relative "tidied"

module Cutter
  module BuildCop
    class GreenBranch
      def initialize(guarded, run, github, clones)
        @guarded = guarded
        @run = run
        @github = github
        @clones = clones
      end

      def decision
        fault || Tidied.of(@guarded.quiet.green(@run), Leftovers.new(@guarded, @github).trials)
      end

      private

      def fault
        red = @guarded.runs.older(@run).first
        return unless red&.red?

        # Once anybody pushes, there is a run that tries again.
        commits = commits_since(red)
        commit = commits.undone if commits.newest?(@run.commit)
        NumberAtFault.new(@guarded.name, red, commit.released_tags.to_a) if commit && broke?(commit, red)
      end

      def broke?(commit, red)
        # Only the run that made the commit shows what failed with it.
        maker = Maker.new(@guarded, commit, @clones)
        maker.listed == red && maker.outcome(red, @github).failed_twice?
      end

      def commits_since(red) = BranchCommits.new(@github.commits(red.commit, @guarded.name).reverse)
    end
  end
end
