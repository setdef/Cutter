# frozen_string_literal: true

require_relative "series"

module Cutter
  class RewordingDoubt
    REWORDED = "since only commits that change documentation alone reworded"

    # The words that differ for one entry and for several.
    ONE = { them: "it", again: "add it again if it states" }.freeze
    SEVERAL = { them: "them", again: "add again any of them that states" }.freeze

    def initialize(entries, tag, changelog)
      @entries = entries
      @tag = tag
      @changelog = changelog
      @words = entries.one? ? ONE : SEVERAL
    end

    def counted = said { |named, them| "Cutter counts #{named} as #{@tag}'s, #{REWORDED} #{them}" }

    def taken
      said do |named, them|
        "Cutter took #{named} out of ## [Unreleased] with #{@tag}'s entries, #{REWORDED} #{them}; " \
          "#{@words.fetch(:again)} a change that #{@tag} doesn't have"
      end
    end

    private

    def said
      # No entry, nothing to say, so that a caller says each of none.
      return [] if @entries.empty?

      quoted = Series.new(@entries.map { "\"#{it.first_line}\"" })
      [yield("#{quoted} in #{@changelog}", @words.fetch(:them))]
    end
  end
end
