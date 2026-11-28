# frozen_string_literal: true

require_relative "change_group"
require_relative "list_item"
require_relative "section_part"

module Cutter
  class SectionGroup
    def initialize(lines, places, finish)
      @lines = lines
      @places = places
      @finish = finish
    end

    def spans_without(listed)
      spans = parts.filter_map { |part| part.span if listed.take?(part.item) }
      emptied?(spans) ? [@places.first.to_i...@finish] : spans
    end

    private

    def parts
      split = @places.slice_before { ListItem::START.match?(@lines.fetch(it)) }.to_a
      split.each_with_index.map { |places, at| SectionPart.new(@lines, places, split.dig(at + 1, 0) || @finish) }
    end

    def emptied?(spans)
      heading = @places.first.to_i
      return false if spans.empty? || !ChangeGroup::HEADING.match?(@lines.fetch(heading))

      ((heading + 1)...@finish).none? { |place| spans.none? { it.cover?(place) } && @lines.fetch(place).match?(/\S/) }
    end
  end
end
