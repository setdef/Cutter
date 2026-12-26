# frozen_string_literal: true

require_relative "apart"
require_relative "bisected"
require_relative "lasting"

module Cutter
  module BuildCop
    class Retrial
      def initialize(failure, finding, before)
        @failure = failure
        @finding = finding
        @before = before
      end

      def decision
        # A failure from outside the repository may begin or end between two
        # tries, so only jobs that ran at both at once tell the commits apart.
        blamed = @before.passes.beside(failing)
        blamed.any? ? Bisected.new(@finding.broke(blamed, @before.run), @finding.trials) : unblamed
      end

      def lasting(tried) = Lasting.new(@failure, @finding, tried).decision

      def unrun(tried) = @finding.unrun(tried)

      def steps = @finding.steps

      private

      def failing = @finding.failing

      def unblamed
        both = @before.passes.among(failing)
        # The job may still run beside the commit's, in a try that goes on.
        both.any? && !@before.going? ? compared(both) : @before.unpassed(self)
      end

      def compared(both)
        apart = Apart.new(@before, both)
        return @finding.again(apart) unless @finding.spent? || apart.spent?

        Bisected.new(@finding.incomparable(apart), @finding.trials)
      end
    end
  end
end
