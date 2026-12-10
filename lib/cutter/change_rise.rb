# frozen_string_literal: true

module Cutter
  class ChangeRise
    def initialize(released, added)
      @left = released.sort
      @risen = added.sort_by { |place, rank| [-rank, place] }.filter_map { |place, rank| place if rose?(rank) }
    end

    # @dynamic risen, left
    attr_reader :risen, :left

    private

    def rose?(rank)
      # From the most change down, each added entry takes the released entry
      # of the least change at or above its own. One that finds none rose
      # above every released entry left, unless none is left at all, as when
      # more entries took the place of fewer.
      taken = @left.index { it >= rank }
      return @left.any? unless taken

      @left.delete_at(taken)
      false
    end
  end
end
