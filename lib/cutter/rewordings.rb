# frozen_string_literal: true

require_relative "judged_block"

module Cutter
  class Rewordings
    def initialize(changes, added, ranks)
      @blocks = changes.map { JudgedBlock.new(it, ranks) }
      @added = added
      @ranks = ranks
    end

    def reworded = [*replacing, *unplaced] - risen

    def replacements = @blocks.flat_map(&:replaced)

    private

    def replacing = @blocks.flat_map(&:replacing)

    def unplaced
      # A released entry went with nothing in its place, so any entry added
      # elsewhere may be it, moved and reworded.
      @blocks.any?(&:bare?) ? @added - replacing : []
    end

    def risen
      # An entry whose change rose above that of the released entries it
      # may be is new, so the release it calls for isn't lost to a rewording.
      [*@blocks.flat_map(&:risen), *@ranks.rise(@blocks.flat_map(&:left), unplaced).risen]
    end
  end
end
