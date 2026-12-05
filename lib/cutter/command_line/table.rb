# frozen_string_literal: true

module Cutter
  module CommandLine
    class Table
      def initialize(heading, rows)
        @heading = heading
        @rows = rows
      end

      def to_s
        width = @rows.map { |left, _| left.size }.max.to_i
        "#{@heading}:\n#{@rows.map { |left, right| "  #{left.ljust(width)}  #{right}\n" }.join}"
      end
    end
  end
end
