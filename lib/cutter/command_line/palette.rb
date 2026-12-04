# frozen_string_literal: true

module Cutter
  module CommandLine
    class Palette
      # The escape that sets each style on a terminal.
      ANSI = { bold: "\e[1m", red: "\e[31m", green: "\e[32m" }.freeze

      # The escape that sets every style back.
      RESET = "\e[0m"

      def initialize(codes)
        @codes = codes
      end

      def paint(text, style)
        code = @codes.fetch(style, nil)
        code ? "#{code}#{text}#{RESET}" : text
      end
    end
  end
end
