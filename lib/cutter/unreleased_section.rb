# frozen_string_literal: true

require_relative "change_group"
require_relative "section_group"

module Cutter
  class UnreleasedSection
    def initialize(lines, visible, range)
      @lines = lines
      @visible = visible
      @range = range
    end

    def without(listed)
      gone = groups.flat_map { it.spans_without(listed) }
      spaced(@range.reject { |place| gone.any? { it.cover?(place) } })
    end

    private

    def groups
      split = @visible.slice_before { heading?(it) }.to_a
      split.each_with_index.map { |places, at| SectionGroup.new(@lines, places, split.dig(at + 1, 0) || @range.end) }
    end

    def spaced(places)
      # A heading after an entry that was taken away gets the blank line that
      # the entry's lines ended with.
      places.zip([nil, *places]).flat_map { |place, before| [*gap(before, place), @lines.fetch(place)] }
    end

    def gap(before, place) = before && heading?(place) && @lines.fetch(before).match?(/\S/) ? [""] : []

    def heading?(place) = @visible.include?(place) && ChangeGroup::HEADING.match?(@lines.fetch(place))
  end
end
