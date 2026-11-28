# frozen_string_literal: true

require_relative "decision"

module Cutter
  module BuildCop
    class Revert < Decision
      def initialize(failure, commit, clone)
        super(failure)
        @commit = commit
        @clone = clone
      end

      def action = "revert"

      def commit = @commit.sha

      def summary
        said("It failed again, and #{@commit.short} is the only commit it tested since the last passing run, so " \
             "the build cop reverts it, pushes the revert to #{failure.branch}, and starts CI there.")
      end

      def take(hands) = hands.revert(@clone)
    end
  end
end
