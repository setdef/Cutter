# frozen_string_literal: true

module Cutter
  class JudgedBlock
    def initialize(block, ranks)
      @block = block
      @rise = ranks.rise(ranks.released(block.gone), block.replacing)
    end

    def replacing = @block.replacing

    def risen = @rise.risen

    def bare? = @block.bare?

    def left = bare? ? @rise.left : []

    def replaced
      # Where more entries took the place of fewer released ones, nothing
      # tells which of them are new, so none is a rewording for certain.
      kept = @block.among(@block.gone, replacing - risen)
      @block.crowded? || kept.added.empty? ? [] : [kept]
    end
  end
end
