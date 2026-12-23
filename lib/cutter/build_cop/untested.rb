# frozen_string_literal: true

require_relative "clear"
require_relative "verbatim"

module Cutter
  module BuildCop
    class Untested < Clear
      def initialize(branch, why, tip)
        super(branch, why)
        @tip = tip
      end

      def summary
        "#{super} No #{run_kind} tests #{@tip.short}, the tip of #{Verbatim.new(branch)}, so it starts " \
          "#{workflow_kind} there."
      end

      def take(hands) = hands.start_ci(branch)

      class PerPush < Untested
        def take(hands) = hands.start_per_push(branch)

        private

        def run_kind = "per-push run"

        def workflow_kind = "the per-push workflow"
      end

      private

      def run_kind = "CI run"

      def workflow_kind = "CI"
    end
  end
end
