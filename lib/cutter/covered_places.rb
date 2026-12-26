# frozen_string_literal: true

require_relative "series"

module Cutter
  class CoveredPlaces
    def initialize(places, line)
      @places = places
      @versions = places.filter_map { line.read(it) }
    end

    def lowest
      # A file is no further than its lowest version, whatever its other
      # places state.
      @versions.min
    end

    def stated = behind.map(&:version).first

    def lines
      numbers = behind.map { it.line.to_s }.uniq
      "line#{'s' if numbers.size > 1} #{Series.new(numbers)}"
    end

    def written(text, version)
      # From the last place to the first, so that a longer version moves no
      # place still to be written.
      @places.reverse.reduce(text) { |written, place| place.within(written).written(version) }
    end

    private

    def behind = @places.zip(@versions).filter_map { |place, version| place if version == lowest }
  end
end
