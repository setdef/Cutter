# frozen_string_literal: true

module Cutter
  module BuildCop
    class Reverts
      def initialize(clones, branch)
        @clones = clones
        @branch = branch
        @undone = {}
      end

      def of?(later, commit) = later.names?(commit) && undone?(later, commit)

      private

      def undone?(later, commit)
        # Each judgment fetches both commits, so a run judges a pair once.
        pair = [later, commit]
        @undone.fetch(pair) { @undone[pair] = clone.undoes?(later.sha, commit.sha) }
      end

      def clone
        # A clone that undoes? fetched in would lose a revert made in it, so
        # the revert's clone is the failure's, and this one is its own.
        @clone ||= @clones.of(@branch)
      end
    end
  end
end
