# frozen_string_literal: true

require_relative "change_group"
require_relative "entry"
require_relative "line_blocks"

module Cutter
  class UnreleasedPart
    # Keep a Changelog's headings, in the order it lists them.
    ORDER = Entry::HEADINGS.keys.freeze

    def self.titled(heading) = new(["### #{heading}"])

    def initialize(lines)
      @lines = lines
    end

    def heading = ChangeGroup::HEADING.match(@lines.first.to_s)&.[](:name)

    def under?(name) = heading == name

    def after?(name) = (ORDER.index(heading) || -1) > ORDER.index(name).to_i

    def with(entries)
      # The entries join the list under the heading, with no blank line
      # between them and the items before them.
      items = entries.flat_map { it.to_s.lines(chomp: true) }
      UnreleasedPart.new(LineBlocks.join([@lines.take(1), [*LineBlocks.trim(@lines.drop(1)), *items]]))
    end

    def to_a = @lines
  end
end
