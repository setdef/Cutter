# frozen_string_literal: true

module Cutter
  module BuildCop
    class Reverts
      def initialize(failure)
        @failure = failure
        @undone = {}
      end

      def of?(later, commit) = undone(later).include?(commit.sha)

      def revert?(commit) = undone(commit).any?

      private

      def undone(later)
        # Each judgment fetches both commits, so a run judges a commit once.
        sha = later.sha
        @undone[sha] ||= later.named.select { @failure.clone.undoes?(sha, it) }
      end
    end
  end
end
