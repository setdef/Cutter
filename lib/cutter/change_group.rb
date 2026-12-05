# frozen_string_literal: true

require_relative "entry"
require_relative "lined_problem"
require_relative "list_item"

module Cutter
  class ChangeGroup
    HEADING = /\A### +(?<name>.*?)\s*\z/

    def initialize(lines, places)
      @lines = lines
      @places = places
      @name = HEADING.match(lines.first.to_s)&.[](:name)
      @items = ListItem.split(lines).select(&:item?)
    end

    def problem
      return heading_problem if @name

      first = @lines.index { ListItem::START.match?(it) }
      LinedProblem.new("lists an entry under ## [Unreleased] before its first ### heading", line(first)) if first
    end

    def entries
      heading = @name
      return [] unless heading && Entry::HEADINGS.key?(heading)

      @items.map { Entry.new(heading, it.text) }
    end

    private

    def heading_problem
      return if Entry::HEADINGS.key?(@name)

      LinedProblem.new("has ### #{@name} under ## [Unreleased], where Cutter reads only " \
                       "#{Entry::HEADINGS.keys.map { "### #{it}" }.join(', ')}", line(0))
    end

    def line(at) = @places.fetch(at) + 1
  end
end
