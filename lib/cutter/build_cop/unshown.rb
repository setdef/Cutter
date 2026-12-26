# frozen_string_literal: true

require_relative "passes"

module Cutter
  module BuildCop
    class Unshown
      # @dynamic passes
      attr_reader :passes

      def initialize
        @passes = Passes.new([])
      end

      def run = nil
    end
  end
end
