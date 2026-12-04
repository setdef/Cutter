# frozen_string_literal: true

module Cutter
  class LengthRow
    def initialize(equal, below)
      @equal = equal
      @below = below
    end

    def to_a
      @equal.each_index.reverse_each.with_object(Array.new(@equal.size + 1, 0)) do |new, lengths|
        lengths[new] = length(new, lengths)
      end
    end

    private

    def length(new, lengths)
      after = new + 1
      @equal.fetch(new) ? @below.fetch(after) + 1 : [@below.fetch(new), lengths.fetch(after)].max
    end
  end
end
