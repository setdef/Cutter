# frozen_string_literal: true

module Cutter
  module Issues
    class Tally
      def initialize(desk)
        @desk = desk
        @concerns = []
        @cleared = []
      end

      def left(concern) = @concerns << concern

      def gone(key) = @cleared << key

      def settle(status) = @desk.settle(@concerns, @cleared, status)
    end
  end
end
