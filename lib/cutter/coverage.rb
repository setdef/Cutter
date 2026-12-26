# frozen_string_literal: true

require_relative "claims"

module Cutter
  class Coverage
    def initialize(own, entries, kept)
      @own = own
      @entries = entries
      @kept = kept
    end

    def of(texts, declared)
      # A place is written by the first of these that covers it: the project's
      # declaration of its line, an entry with `paths`, what Cutter finds, and
      # a lockfile's pins.
      covered = [*declared, *@entries.stated(texts, @kept, Claims.new(declared))]
      pinned(Claims.new(covered).with(@own - declared))
    end

    private

    def pinned(stated)
      claims = Claims.new(stated)
      [*stated, *stated.flat_map { it.pins(@kept, claims) }.select(&:version)]
    end
  end
end
