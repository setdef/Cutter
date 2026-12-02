# frozen_string_literal: true

require_relative "../git"

module Cutter
  module BuildCop
    class Clone
      def initialize(checkout, git)
        @checkout = checkout
        @git = git
      end

      def branch = @checkout.branch

      def revert(commit, message)
        # A revert needs the commit and its parent, which the branch's tip may
        # be far ahead of.
        @checkout.fetch(commit, depth: 2)
        _, applied = @git.try(["revert", "--no-commit", commit])
        return conflicts unless applied

        @checkout.commit(message)
        []
      end

      def undoes?(later, commit)
        @checkout.fetch(later, commit, depth: 2)
        # git reverts a commit by merging its parent into the branch, with the
        # commit as the merge's base. A commit that undoes it holds the tree
        # that merge makes on the commit's own parent.
        tree, clean = @git.try(["merge-tree", "--write-tree", "--merge-base=#{commit}", "#{later}^", "#{commit}^"])
        clean && tree.lines.first.to_s.strip == @git.run(["rev-parse", "#{later}^{tree}"]).strip
      rescue GitFailure
        # A commit the remote lacks undoes nothing on the branch.
        false
      end

      def push
        moved = "#{branch} moved while the build cop reverted a commit on it; its next run decides again"
        @checkout.push.unpushed(moved, "git push failed")
      end

      private

      def conflicts
        paths = @git.run(%w[diff --name-only -z --diff-filter=U]).split("\0")
        paths.empty? ? raise(GitFailure, "git revert failed") : paths
      end
    end
  end
end
