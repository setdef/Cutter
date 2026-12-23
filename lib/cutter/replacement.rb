# frozen_string_literal: true

require_relative "waiting_entries"

module Cutter
  class Replacement
    def initialize(gone, added)
      @gone = gone
      @added = added
    end

    def within(entries)
      places = places(entries)
      # With an entry among them that isn't in `entries`, nothing tells which
      # of the added ones rewords it.
      return entries unless places.all?

      [*entries.reject.with_index { |_, at| places.include?(at) }, *@added]
    end

    private

    def places(entries)
      waiting = WaitingEntries.new(entries)
      @gone.map { waiting.take(it) }
    end
  end
end
