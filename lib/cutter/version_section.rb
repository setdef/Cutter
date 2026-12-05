# frozen_string_literal: true

module Cutter
  class VersionSection
    def initialize(below)
      @below = below.b
      # A section ends where the next one starts, as a TOML table ends at the
      # next line that starts with `[`, so the search can't reach another
      # table's line, such as a dependency's version.
      @ending = below[0].to_s.b
    end

    def lines(lines) = lines.drop_while { !it.starts?(@below) }.drop(1).take_while { !it.starts?(@ending) }

    class Whole
      def lines(lines) = lines
    end

    WHOLE = Whole.new
  end
end
