# frozen_string_literal: true

require_relative "change_block"
require_relative "common_lines"
require_relative "line_place"

module Cutter
  class ChangeBlocks
    def initialize(earlier, later)
      @earlier = earlier
      @later = later
    end

    def among(gone, added) = ChangeBlock.joined(blocks.map { it.among(gone, added) }.reject(&:empty?))

    private

    def blocks
      pairs = CommonLines.new(@earlier.texts, @later.texts).pairs
      starts = [LinePlace.new(0, 0), *pairs.map(&:after_both)]
      ends = [*pairs, LinePlace.new(@earlier.size, @later.size)]
      ends.each_with_index.map { |finish, at| between(starts.fetch(at), finish) }
    end

    def between(start, finish)
      ChangeBlock.new(@earlier.places(start.old...finish.old), @later.places(start.new...finish.new))
    end
  end
end
