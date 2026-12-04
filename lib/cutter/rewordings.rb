# frozen_string_literal: true

module Cutter
  class Rewordings
    def initialize(changes, added)
      @changes = changes
      @added = added
    end

    def reworded = [*replacing, *unplaced]

    def doubtful = [*crowded, *unplaced]

    private

    def replacing = @changes.flat_map(&:replacing)

    def crowded
      # More entries took the place of fewer released ones, and nothing
      # tells which of them are new.
      @changes.flat_map(&:crowded)
    end

    def unplaced
      # A released entry went with nothing in its place, so any entry added
      # elsewhere may be it, moved and reworded.
      @changes.any?(&:bare?) ? @added - replacing : []
    end
  end
end
