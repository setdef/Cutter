# frozen_string_literal: true

module Cutter
  class ChangelogFooter
    # A link's definition, such as `[0.3.2]: https://...`, at the start of a
    # line.
    DEFINITION = /\A\[(?<label>[^\]]+)\]:/
    VERSION = /\A\d+\.\d+\.\d+(?:[-+]|\z)/

    def self.line?(line) = line.strip.empty? || DEFINITION.match?(line)

    def self.label(line) = DEFINITION.match(line)&.[](:label)

    def initialize(lines, record)
      @lines = lines
      @record = record
    end

    def lines
      unreleased = place { it.casecmp?("Unreleased") }
      return around(unreleased, label_at(unreleased), 1) if unreleased

      # Keep a Changelog lists the Unreleased link first, above the releases'.
      around(place { VERSION.match?(it) } || @lines.size, "Unreleased", 0)
    end

    private

    def around(at, label, replaced)
      [*@lines.take(at), @record.unreleased_link(label), *release_link, *@lines.drop(at + replaced)]
    end

    def release_link = place { it == @record.version } ? [] : [@record.release_link]

    def place = @lines.index { |line| ChangelogFooter.label(line)&.then { yield it } }

    def label_at(index) = ChangelogFooter.label(@lines.fetch(index)).to_s
  end
end
