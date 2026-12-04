# frozen_string_literal: true

module Cutter
  class ChangeBlock
    def self.joined(blocks)
      # A block that shares an entry with another is one change with it, as
      # an entry reworded on two of its lines, with one unchanged between
      # them, is one entry.
      blocks.each_with_object([]) do |block, joined|
        sharing = joined.select { block.shares?(it) }
        joined.replace(joined - sharing) << sharing.sum(block)
      end
    end

    def initialize(gone, added)
      @gone = gone
      @added = added
    end

    # @dynamic gone, added
    attr_reader :gone, :added

    def empty? = @gone.empty? && @added.empty?

    def shares?(other) = @gone.intersect?(other.gone) || @added.intersect?(other.added)

    def +(other) = ChangeBlock.new(@gone | other.gone, @added | other.added)

    def among(gone, added) = ChangeBlock.new(@gone & gone, @added & added)

    def replacing = @gone.empty? ? [] : @added

    def crowded = @gone.size < @added.size ? replacing : []

    def bare? = @gone.size > @added.size
  end
end
