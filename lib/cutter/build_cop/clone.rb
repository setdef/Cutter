# frozen_string_literal: true

require_relative "../git"

module Cutter
  module BuildCop
    class Clone
      # The status git exits with for a command line it can't read, as an
      # option an older git doesn't know.
      USAGE = 129
      TOO_OLD = "the build cop needs git 2.40 or later: this runner's git doesn't know `git merge-tree --merge-base`"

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
        reverse(later, commit) == @git.run(["rev-parse", "#{later}^{tree}"]).strip
      rescue GitFailure
        # A commit the remote lacks undoes nothing on the branch.
        false
      end

      def push = landed(@checkout.push)

      def push_with(credentials) = landed(@checkout.push_with(credentials))

      private

      def reverse(later, commit)
        # git reverts a commit by merging its parent into the branch, with the
        # commit as the merge's base. A commit that undoes it holds the tree
        # that merge makes on the commit's own parent.
        tree, status = @git.attempt(["merge-tree", "--write-tree", "--merge-base=#{commit}", "#{later}^", "#{commit}^"])
        # Without the option, the run would judge every revert as no revert.
        raise OldGit, TOO_OLD if status.exitstatus == USAGE

        status.success? ? tree.lines.first.to_s.strip : ""
      end

      def landed(answer)
        answer.unpushed("#{branch} moved while the build cop reverted a commit on it; its next run decides again",
                        "git push failed")
      end

      def conflicts
        paths = @git.run(%w[diff --name-only -z --diff-filter=U]).split("\0")
        paths.empty? ? raise(GitFailure, "git revert failed") : paths
      end
    end
  end
end
