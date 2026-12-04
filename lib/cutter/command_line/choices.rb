# frozen_string_literal: true

module Cutter
  module CommandLine
    class Choices
      def initialize(layouts)
        @layouts = layouts
      end

      def none? = @layouts.empty?

      def listed = @layouts.each_with_index.map { |layout, index| "  #{index + 1}  #{layout.choice}\n" }.join

      def prompt = "Answer #{[*1..@layouts.size].join(' or ')}: "

      def pick(line)
        number = Integer(line.strip, 10, exception: false)
        @layouts[number - 1] if number&.between?(1, @layouts.size)
      end
    end
  end
end
