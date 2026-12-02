# frozen_string_literal: true

module Cutter
  module BuildCop
    class Reverts
      def initialize(failure)
        @failure = failure
        @undone = {}
      end

      def of?(later, commit) = later.names?(commit) && undone?(later, commit)

      private

      def undone?(later, commit)
        # Each judgment fetches both commits, so a run judges a pair once.
        pair = [later, commit]
        @undone.fetch(pair) { @undone[pair] = @failure.clone.undoes?(later.sha, commit.sha) }
      end
    end
  end
end
