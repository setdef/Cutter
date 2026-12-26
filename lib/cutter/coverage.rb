# frozen_string_literal: true

require_relative "claims"

module Cutter
  class Coverage
    def initialize(own, declared, entries)
      @own = own
      @declared = declared
      @entries = entries
    end

    def of(texts)
      # A place is written by the first of these that covers it: a
      # declaration of its line, an entry with `paths`, what Cutter finds, and
      # a lockfile's pins.
      lines = Claims.new(@declared).with(@entries.lines(texts))
      own = [*lines, *(@own - lines)]
      kept = yield(own)
      covered = [*lines, *@entries.stated(texts, kept, Claims.new(lines))]
      Coverage.pinned(Claims.new(covered).with(own - lines), kept)
    end

    def self.pinned(stated, kept)
      claims = Claims.new(stated)
      [*stated, *stated.flat_map { it.pins(kept, claims) }.select(&:version)]
    end
  end
end
