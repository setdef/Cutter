# frozen_string_literal: true

require_relative "length_table"
require_relative "line_place"

module Cutter
  class CommonLines
    def initialize(olds, news)
      @olds = olds
      @news = news
      @table = LengthTable.new(olds, news)
    end

    def pairs = walk.select { same?(it) }

    private

    def walk
      # A pair of equal lines taken as soon as the walk meets it still
      # leaves a longest list of common lines, and the walk then takes the
      # same pairs every time for the same lines.
      Enumerator.produce(LinePlace.new(0, 0)) { step(it) }.take_while { inside?(it) }
    end

    def step(place)
      return place.after_both if same?(place)

      down = place.after_old
      across = place.after_new
      @table.at(down) >= @table.at(across) ? down : across
    end

    def inside?(place) = place.old < @olds.size && place.new < @news.size

    def same?(place) = @olds.fetch(place.old) == @news.fetch(place.new)
  end
end
