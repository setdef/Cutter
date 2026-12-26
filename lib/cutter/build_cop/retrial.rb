# frozen_string_literal: true

require_relative "bisected"
require_relative "clearing"
require_relative "lasting"
require_relative "order"

module Cutter
  module BuildCop
    class Retrial
      def initialize(failure, finding, before)
        @failure = failure
        @finding = finding
        @before = before
        @order = Order.new(finding, before)
      end

      def blames? = broken.any?

      def decision
        blames? ? Bisected.new(@finding.broke(broken, Clearing.new(broken, @before)), @finding.trials) : unblamed
      end

      def lasting(tried) = Lasting.new(@failure, @finding, tried).decision

      def unrun(tried) = @finding.unrun(tried)

      def steps = @finding.steps

      private

      def broken = @order.broken

      def unblamed
        apart = @order.apart
        apart ? compared(apart) : @before.unpassed(self)
      end

      def compared(apart)
        return apart.step(@finding) unless @finding.spent? || apart.spent?

        Bisected.new(@finding.unsettled(apart), @finding.trials)
      end
    end
  end
end
