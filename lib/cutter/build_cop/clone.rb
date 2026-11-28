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
