# frozen_string_literal: true

module Cutter
  module BuildCop
    class Stops
      def initialize(desk, concerns, key)
        @desk = desk
        @concerns = concerns
        @key = key
      end

      def refused(message, status) = @desk.settle([@concerns.refused(message)], [], status)

      def stopped(message, status) = @desk.settle([@concerns.stopped(message)], [], status)

      def passed(status) = @desk.settle([], [@key], status)
    end
  end
end
