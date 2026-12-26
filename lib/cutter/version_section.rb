# frozen_string_literal: true

module Cutter
  class VersionSection
    def initialize(below)
      text = ByteLine.unindented(below)
      @below = text.b
      # The first character whole, not its first byte, so that a section
      # below `§ Install` doesn't end at a line that starts with another
      # character of the same first byte in UTF-8.
      @ending = text[0].to_s.b
    end

    def lines(lines)
      start = lines.index { begins?(it.unindented) }
      start ? within(lines.drop(start + 1), lines.fetch(start).indentation + @ending) : without(lines)
    end

    class Optional < VersionSection
      private

      def without(lines) = lines
    end

    class Whole
      def lines(lines) = lines
    end

    WHOLE = Whole.new

    private

    def begins?(line) = line.start_with?(@below)

    def without(_lines) = []

    def within(lines, boundary)
      # A section ends where the next one of its depth starts, as a TOML
      # table ends at the next line that starts with `[`, or an object of
      # package-lock.json at its next sibling key, so the search can't reach
      # another section's line, such as a dependency's version. The first
      # character of the text below is no space or tab, so a line that
      # starts with the boundary is indented as the line the section begins
      # below.
      lines.take_while { !it.starts?(boundary) }
    end
  end
end
