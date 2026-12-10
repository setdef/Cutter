# frozen_string_literal: true

require_relative "byte_lines"
require_relative "version_around"
require_relative "version_place"
require_relative "version_section"
require_relative "version_spelling"

module Cutter
  class VersionLine
    def self.declared(texts, spelling = VersionSpelling::SEMVER)
      new(before: texts.fetch("before"), after: texts.fetch("after"), below: texts["below"], spelling:)
    end

    def initialize(before:, after:, below: nil, value: VersionAround::VERSION, spelling: VersionSpelling::SEMVER)
      @key = [before, after, below, value]
      @spelling = spelling
      @around = VersionAround.new(before, after, value)
      @section = below ? VersionSection.new(below) : VersionSection::WHOLE
    end

    # @dynamic key
    attr_reader :key

    def stated(text) = place(text)&.version

    def reading(text) = stated(text)&.then { @spelling.read(it) }

    def states?(text, version) = stated(text) == @spelling.spelled(version)

    def written(text, version)
      found = place(text)
      found ? found.written(@spelling.spelled(version)) : text
    end

    private

    def place(text)
      found = @section.lines(ByteLines.new(text).to_a).lazy.filter_map { it.place(@around) }.first
      found&.then { |at, size| VersionPlace.new(text, at, size) }
    end
  end
end
