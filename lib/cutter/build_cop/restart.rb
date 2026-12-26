# frozen_string_literal: true

require_relative "look"

module Cutter
  module BuildCop
    class Restart < Look
      def initialize(failure, trial)
        super(failure)
        @trial = trial
      end

      def take(hands) = hands.try(@trial) { nil }

      private

      def looking = "starts the workflow there again"
    end
  end
end
