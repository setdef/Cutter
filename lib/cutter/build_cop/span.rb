# frozen_string_literal: true

module Cutter
  module BuildCop
    class Span
      # @dynamic failed
      attr_reader :failed

      def initialize(passed, failed)
        @passed = passed
        @failed = failed
      end

      def narrow? = @failed - @passed == 1

      def last_of?(suspects) = @failed == suspects.size - 1

      def middle = (@passed + @failed) / 2

      def tried? = !@passed.negative?

      def earlier = Span.new(@passed, middle)

      def later = Span.new(middle, @failed)
    end
  end
end
