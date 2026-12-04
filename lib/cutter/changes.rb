# frozen_string_literal: true

require_relative "entry"
require_relative "entry_match"
require_relative "version"

module Cutter
  class Changes
    include Enumerable

    # From the least a change can raise a version to the most.
    ORDER = %i[patch minor major].freeze

    def initialize(entries)
      @entries = entries
    end

    def each(&) = @entries.each(&)

    def since(earlier)
      listed = earlier.map(&:text).tally
      taken = Hash.new(0)
      Changes.new(@entries.reject { |entry| entry.text.then { listed.fetch(it, 0) >= (taken[it] += 1) } })
    end

    def against(released) = EntryMatch.new(released, self)

    def empty? = @entries.empty?

    def fix? = !empty? && @entries.all? { it.change == :patch }

    def version_after(previous) = previous ? previous.after(change) : Version::FIRST

    def notes
      @entries.group_by(&:heading).map { |heading, entries| "### #{heading}\n\n#{entries.join("\n")}\n" }.join("\n")
    end

    private

    def change = ORDER.rfind { |level| @entries.any? { it.change == level } } || :patch
  end
end
