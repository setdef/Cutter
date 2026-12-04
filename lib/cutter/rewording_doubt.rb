# frozen_string_literal: true

require_relative "series"

module Cutter
  class RewordingDoubt
    # The words that differ for one entry and for several.
    ONE = { are: "is a new entry or one", them: "it", again: "add it again if it is new" }.freeze
    SEVERAL = { are: "are new entries or some", them: "them", again: "add again any of them that is new" }.freeze

    def initialize(entries, tag, changelog)
      @entries = entries
      @tag = tag
      @changelog = changelog
      @words = entries.one? ? ONE : SEVERAL
    end

    def counted = said("so it counts #{@words.fetch(:them)} as #{@tag}'s")

    def taken
      said("so it took #{@words.fetch(:them)} out of ## [Unreleased] with #{@tag}'s entries; " \
           "#{@words.fetch(:again)}")
    end

    private

    def said(outcome)
      # No entry, nothing to say, so that a caller says each of none.
      return [] if @entries.empty?

      ["Cutter can't tell whether #{Series.new(@entries.map { "\"#{it.first_line}\"" })} in #{@changelog} " \
       "#{@words.fetch(:are)} of #{@tag}'s reworded or moved, #{outcome}"]
    end
  end
end
