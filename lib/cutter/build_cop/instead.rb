# frozen_string_literal: true

module Cutter
  module BuildCop
    class Instead
      # @dynamic decision
      attr_reader :decision

      def initialize(decision)
        @decision = decision
      end
    end
  end
end
