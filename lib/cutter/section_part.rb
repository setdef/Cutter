# frozen_string_literal: true

require_relative "list_item"

module Cutter
  class SectionPart
    def initialize(lines, places, finish)
      @lines = lines
      @places = places
      @finish = finish
    end

    def item = ListItem.new(@places.map { @lines.fetch(it) })

    def span
      # An indented line after the item's own, such as a line of a code block
      # the reader skips, is still part of the item in Markdown.
      after = @places.fetch(item.size - 1) + 1
      @places.fetch(0)...((after...@finish).find { @lines.fetch(it).match?(/\A\S/) } || @finish)
    end
  end
end
