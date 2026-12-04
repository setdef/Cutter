# frozen_string_literal: true

require_relative "change_group"
require_relative "changes"
require_relative "visible_lines"

module Cutter
  class Changelog
    UNRELEASED = /\A## \[Unreleased\]\s*\z/
    # The section ends at the next heading of level 1 or 2, such as a
    # release's `## [0.3.2] - 2026-11-02`.
    SECTION_END = /\A##?(?:\s|\z)/

    # The mark that some editors put at the start of a UTF-8 file.
    BYTE_ORDER_MARK = "\uFEFF"

    def initialize(text)
      @lines = text.delete_prefix(BYTE_ORDER_MARK).lines(chomp: true)
      start = @lines.index { UNRELEASED.match?(it) }
      @section = start && VisibleLines.new(@lines.drop(start + 1)).take_while { !SECTION_END.match?(it) }
    end

    def released?(version) = @lines.any? { it.match?(/\A## \[#{Regexp.escape(version.to_s)}\](?:\s|\z)/) }

    def problem = problems.first

    def problems
      return ["has no ## [Unreleased] heading"] unless @section

      groups.filter_map(&:problem)
    end

    def changes = Changes.new(groups.flat_map(&:entries))

    private

    def groups = (@section || []).slice_before(ChangeGroup::HEADING).map { ChangeGroup.new(it) }
  end
end
