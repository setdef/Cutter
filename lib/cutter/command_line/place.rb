# frozen_string_literal: true

module Cutter
  module CommandLine
    class Place
      def self.start_of(line) = line ? new(line, 1) : new

      def self.of_node(node) = node ? new(node.start_line + 1, node.start_column + 1) : new

      def initialize(line = nil, column = nil)
        @line = line
        @column = column
      end

      def to_h = { line: @line, column: @column }

      def text = [@line, @column].compact.map { ":#{it}" }.join

      def annotation = { line: @line, col: @column }.compact.map { |name, number| ",#{name}=#{number}" }.join
    end
  end
end
