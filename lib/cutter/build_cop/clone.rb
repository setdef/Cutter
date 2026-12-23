# frozen_string_literal: true

require_relative "fetch"
require_relative "../git"
require_relative "later"
require_relative "refused"
require_relative "reversal"

module Cutter
  module BuildCop
    class Clone
      def initialize(checkout, git)
        @checkout = checkout
        @fetch = Fetch.new(checkout)
        @git = git
      end

      def branch = @checkout.branch

      def revert(commit, message)
        @fetch.call(commit)
        _, applied = @git.try(["revert", "--no-commit", commit])
        return conflicts unless applied

        @checkout.commit(message)
        []
      end

      def undoes?(later, commit)
        @fetch.call(later, commit)
        # A commit that undoes another holds the tree that git's revert of the
        # other makes on the commit's own parent.
        Reversal.new(@git, commit, "#{later}^").tree == @git.run(["rev-parse", "#{later}^{tree}"]).strip
      rescue FetchDenied
        # Every run gets the same answer, which a commit the remote lacks
        # doesn't give.
        raise
      rescue GitFailure
        # A commit the remote lacks undoes nothing on the branch.
        false
      end

      def push = landed(@checkout.push)

      def push_with(credentials) = landed(@checkout.push_with(credentials))

      private

      def landed(answer)
        # A person's push that came first may be the fix, and a push that
        # failed may not fail again, so a later run of the build cop decides
        # again. GitHub's refusal stays a text for a person: the next run
        # would push the same revert and be refused again.
        moved = "#{branch} moved while the build cop reverted a commit on it; its next run decides again"
        failed = Later.new("git push failed; the build cop's next run decides again")
        # A token that may not push is refused the same way in every run.
        refusal = answer.unpushed_or_denied(Later::Raced.new(moved), failed)
        refusal.is_a?(String) ? Refused.new(refusal) : refusal
      end

      def conflicts
        paths = @git.run(%w[diff --name-only -z --diff-filter=U]).split("\0")
        paths.empty? ? raise(GitFailure, "git revert failed") : paths
      end
    end
  end
end
