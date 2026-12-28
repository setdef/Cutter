# frozen_string_literal: true

require_relative "series"

module Cutter
  class RewordingDoubt
    REWORDED = "since only commits that change documentation alone reworded"

    def initialize(entries, tag, changelog)
      @entries = entries
      @tag = tag
      @changelog = changelog
    end

    def counted
      # No entry, nothing to say, so that a caller says each of none.
      return [] if @entries.empty?

      quoted = Series.new(@entries.map { "\"#{it.first_line}\"" })
      ["Cutter counts #{quoted} in #{@changelog} as #{@tag}'s, #{REWORDED} #{@entries.one? ? 'it' : 'them'}"]
    end
  end
end
