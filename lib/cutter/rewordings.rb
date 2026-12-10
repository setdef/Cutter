# frozen_string_literal: true

module Cutter
  class Rewordings
    def initialize(changes, added, ranks)
      @changes = changes
      @added = added
      @ranks = ranks
      @rises = nil
    end

    def reworded = [*replacing, *unplaced] - risen

    def doubtful = [*crowded, *unplaced] - risen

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

    def risen
      # An entry whose change rose above that of the released entries it
      # may be is new, so the release it calls for isn't lost to a rewording.
      [*rises.flat_map(&:risen), *@ranks.rise(left, unplaced).risen]
    end

    def rises = @rises ||= @changes.map { @ranks.rise(@ranks.released(it.gone), it.replacing) }

    def left = rises.select.with_index { |_, at| @changes.fetch(at).bare? }.flat_map(&:left)
  end
end
