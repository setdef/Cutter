# frozen_string_literal: true

module Cutter
  class ListItem
    # A list item at the start of a line. An item further in belongs to the
    # item before it.
    START = /\A[-*+][ \t]+/
    # An item runs on through blank lines and indented lines, and through
    # text right after a line of its own, as a Markdown list item does. A
    # heading, or text at the start of a line after a blank line, ends it.
    ENDING = /\n(?:[ \t]*\n)+(?=\S)|\n(?=#)/

    def self.split(lines) = lines.slice_before(START).map { new(it) }

    def initialize(lines)
      @lines = lines
    end

    def item? = START.match?(@lines.first.to_s)

    def text = own.gsub(/[ \t]+$/, "").rstrip.sub(START, "")

    def size = own.count("\n") + 1

    private

    def own = @lines.join("\n").split(ENDING, 2).first.to_s
  end
end
