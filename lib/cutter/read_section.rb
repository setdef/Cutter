# frozen_string_literal: true

require_relative "change_group"
require_relative "visible_lines"

module Cutter
  class ReadSection
    def initialize(lines, first, ending)
      @lines = lines
      @first = first
      @ending = ending
    end

    def groups = places.slice_before { heading?(it) }.map { |group| ChangeGroup.new(lines_at(group), group) }

    private

    def places
      rest = @lines.drop(@first)
      VisibleLines.new(rest).indices.take_while { !@ending.match?(rest.fetch(it)) }.map { it + @first }
    end

    def heading?(place) = ChangeGroup::HEADING.match?(@lines.fetch(place))

    def lines_at(places) = places.map { @lines.fetch(it) }
  end
end
