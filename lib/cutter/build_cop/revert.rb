# frozen_string_literal: true

require_relative "decision"

module Cutter
  module BuildCop
    class Revert < Decision
      def initialize(failure, blame, clone)
        super(failure)
        @blame = blame
        @clone = clone
      end

      def action = "revert"

      def commit = @blame.commit.sha

      def summary
        said("It failed again, and #{@blame}, so the build cop reverts it, pushes the revert to " \
             "#{failure.shown_branch}, and starts CI there.")
      end

      def take(hands) = hands.revert(@clone)
    end
  end
end
