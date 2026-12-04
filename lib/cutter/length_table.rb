# frozen_string_literal: true

require_relative "length_row"

module Cutter
  class LengthTable
    def initialize(olds, news)
      # Each row holds, for each place in `news` and the place after its
      # last line, how long a common list the lines from there on have with
      # the lines of `olds` from the row's line on. The last row, after
      # every line of `olds`, holds none.
      last = Array.new(news.size + 1, 0)
      below = last
      rows = olds.reverse_each.map { |line| below = LengthRow.new(news.map { line == it }, below).to_a }
      @rows = rows.reverse << last
    end

    def at(place) = @rows.fetch(place.old).fetch(place.new)
  end
end
