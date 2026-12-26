# frozen_string_literal: true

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
        # A failure that ends between the two tries passes the commit before
        # it too, so the commit has to fail while the other runs, or after it.
        blamed = failing.outlasting(@before.passes)
        blamed.any? ? Bisected.new(@finding.broke(blamed, @before.run), @finding.trials) : unblamed
      end

      def lasting(tried) = Lasting.new(@failure, @finding, tried).decision

      def unrun(tried) = @finding.unrun(tried)

      def steps = @finding.steps

      private

      def failing = @finding.failing

      def unblamed
        both = failing.passed_in(@before.passes)
        both.any? ? @finding.again(both, @before.run) : @before.unpassed(self)
      end
    end
  end
end
