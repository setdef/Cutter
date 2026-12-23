# frozen_string_literal: true

require_relative "changes"
require_relative "dated_sections"
require_relative "lined_problem"
require_relative "read_section"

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
      @dated = DatedSections.new(@lines, SECTION_END)
      start = @lines.index { UNRELEASED.match?(it) }
      @section = start && ReadSection.new(@lines, start + 1, SECTION_END)
    end

    def released?(version) = @lines.any? { it.match?(/\A## \[#{Regexp.escape(version.to_s)}\](?:\s|\z)/) }

    def versions = @dated.versions

    def dated(version) = @dated.changes(version)

    def problem = problems.first

    def problems = located_problems.map(&:message)

    def located_problems
      return [LinedProblem.new("has no ## [Unreleased] heading")] unless @section

      groups.filter_map(&:problem)
    end

    def changes = Changes.new(groups.flat_map(&:entries))

    private

    def groups = Array(@section&.groups)
  end
end
