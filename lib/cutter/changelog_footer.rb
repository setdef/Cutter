# frozen_string_literal: true

module Cutter
  class ChangelogFooter
    # A link's definition, such as `[0.3.2]: https://...`, at the start of a
    # line.
    DEFINITION = /\A\[(?<label>[^\]]+)\]:/
    VERSION = /\A\d+\.\d+\.\d+(?:[-+]|\z)/

    def self.line?(line) = line.strip.empty? || DEFINITION.match?(line)

    def self.label(line) = DEFINITION.match(line)&.[](:label)

    def initialize(lines, records)
      @lines = lines
      @records = records
      @record = records.fetch(0)
    end

    def lines
      unreleased = place { it.casecmp?("Unreleased") }
      return around(unreleased, unreleased_link(@lines.fetch(unreleased)), 1) if unreleased

      # Keep a Changelog lists the Unreleased link first, above the releases'.
      around(place { VERSION.match?(it) } || @lines.size, unreleased_link(nil), 0)
    end

    private

    def around(at, link, replaced) = [*@lines.take(at), *[link].compact, *release_links, *@lines.drop(at + replaced)]

    def unreleased_link(line)
      return line unless @record.moves_unreleased?

      @record.unreleased_link(line&.then { ChangelogFooter.label(it) } || "Unreleased")
    end

    def release_links
      @records.reject { |record| place { it == record.version } }.map(&:release_link)
    end

    def place = @lines.index { |line| ChangelogFooter.label(line)&.then { yield it } }
  end
end
