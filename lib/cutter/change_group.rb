# frozen_string_literal: true

require_relative "entry"

module Cutter
  class ChangeGroup
    HEADING = /\A### +(?<name>.*?)\s*\z/

    def initialize(lines)
      @name = HEADING.match(lines.first.to_s)&.[](:name)
      @items = lines.slice_before(Entry::ITEM).select { Entry::ITEM.match?(it.first.to_s) }
    end

    def problem
      return heading_problem if @name

      "lists an entry under ## [Unreleased] before its first ### heading" unless @items.empty?
    end

    def entries
      heading = @name
      return [] unless heading && Entry::HEADINGS.key?(heading)

      @items.map { Entry.read(heading, it) }
    end

    private

    def heading_problem
      return if Entry::HEADINGS.key?(@name)

      "has ### #{@name} under ## [Unreleased], where Cutter reads only " \
        "#{Entry::HEADINGS.keys.map { "### #{it}" }.join(', ')}"
    end
  end
end
