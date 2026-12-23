# frozen_string_literal: true

module Cutter
  module BuildCop
    class LineSpan
      def self.at(text)
        # git leaves out a count of 1, counts lines from 1, and gives the line
        # before the place for a count of 0.
        line, size = "#{text},1".split(",").map(&:to_i)
        count = size.to_i
        new(line.to_i - [count, 1].min, count)
      end

      def initialize(first, size)
        @first = first
        @size = size
      end

      # @dynamic first, size
      attr_reader :first, :size

      def after = @first + @size

      def empty? = @size.zero?

      def above?(other) = after <= other.first

      def moved(count) = LineSpan.new(@first + count, @size)

      def widened = LineSpan.new(@first - 1, @size + 2)

      def replaced(lines, others) = [*lines.take(@first), *others, *lines.drop(after)]

      def among(lines) = lines.slice(@first, @size).to_a
    end
  end
end
