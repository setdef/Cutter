# frozen_string_literal: true

require_relative "problem"

module Cutter
  module Npm
    class StoppedShipment
      def self.of(texts) = new(Problem.all(texts))

      def initialize(problems)
        @problems = problems
      end

      # @dynamic problems
      attr_reader :problems

      def depth = 0

      def publish(_wave, _delivery) = []

      def unshown(_late) = nil
    end
  end
end
