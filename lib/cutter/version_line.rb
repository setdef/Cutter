# frozen_string_literal: true

require_relative "byte_lines"
require_relative "sought"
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

    def sought
      before, after, below = @key
      Sought.new(before, after, below)
    end

    def where(_text) = ""

    def pins = []

    def places(text) = [place(text)].compact

    def unlimited = self

    def every(text)
      # Most files an entry's paths match hold none of its texts.
      return [] unless @around.in?(text)

      @section.lines(ByteLines.new(text).to_a)
              .flat_map { it.places(@around) }
              .map { |at, size| VersionPlace.new(text, at, size) }
    end

    def read(place) = @spelling.read(place.version)

    def spelled(version) = @spelling.spelled(version)

    def stated(text) = place(text)&.version

    def reading(text) = place(text)&.then { read(it) }

    def states?(text, version) = stated(text) == spelled(version)

    def written(text, version) = place(text)&.written(spelled(version)) || text

    private

    def place(text) = every(text).first
  end
end
