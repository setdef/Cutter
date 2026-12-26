# frozen_string_literal: true

require_relative "covered_places"
require_relative "higher_versions"

module Cutter
  class CoveredLines
    def initialize(line, kept, claimed = [])
      @line = line
      @kept = kept
      @claimed = claimed
    end

    def key = @line.key

    def pins = []

    def sought = @line.sought

    def places(text)
      # Found again in each text, since the tip's may have more places, or
      # fewer, than the run's commit has.
      taken = @claimed.flat_map { it.places(text) }.map(&:at)
      @line.every(text).select { @kept.include?(@line.read(it)) && !taken.include?(it.at) }
    end

    def unlimited = CoveredLines.new(@line, HigherVersions::ALL)

    def read(place) = @line.read(place)

    def stated(text) = found(text).stated

    def reading(text) = found(text).lowest

    def states?(text, version) = reading(text) == version

    def written(text, version) = found(text).written(text, @line.spelled(version))

    def where(text) = " on #{found(text).lines}"

    private

    def found(text) = CoveredPlaces.new(places(text), @line)
  end
end
