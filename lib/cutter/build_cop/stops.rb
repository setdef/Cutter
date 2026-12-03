# frozen_string_literal: true

module Cutter
  module BuildCop
    class Stops
      def initialize(desk, concerns, key)
        @desk = desk
        @concerns = concerns
        @key = key
      end

      def refused(message, status) = file(@concerns.refused(message), status)

      def passed(status) = @desk.settle([], [@key], status)

      def elsewhere(status) = @desk.settle([], [], status)

      private

      def file(concern, status) = @desk.settle([concern], [], status)
    end
  end
end
