# frozen_string_literal: true

require_relative "changes"
require_relative "read_section"
require_relative "visible_lines"

module Cutter
  class DatedSections
    # A release's heading, such as `## [0.3.2] - 2026-11-02` or `## [0.3.2]`.
    HEADING = /\A## \[(?<version>\d[^\]]*)\](?:\s|\z)/

    def initialize(lines, ending)
      @lines = lines
      @ending = ending
      @places = nil
      @sections = nil
    end

    def versions = sections.keys

    def changes(version) = Changes.new(sections[version.to_s].to_a)

    private

    def sections
      # Each section is read up to the next heading alone, so that a long
      # changelog isn't read to its end once for each release.
      @sections ||= places.zip([*places.drop(1), @lines.size]).to_h do |place, stop|
        [version(place), entries(place, stop)]
      end
    end

    def places = @places ||= VisibleLines.new(@lines).indices.select { HEADING.match?(@lines.fetch(it)) }

    def version(place) = @lines.fetch(place)[HEADING, :version].to_s

    def entries(place, stop) = ReadSection.new(@lines.take(stop.to_i), place + 1, @ending).groups.flat_map(&:entries)
  end
end
