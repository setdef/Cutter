# frozen_string_literal: true

require_relative "entry"
require_relative "entry_match"
require_relative "version"

module Cutter
  class Changes
    include Enumerable

    def initialize(entries)
      @entries = entries
    end

    def each(&) = @entries.each(&)

    def against(released) = EntryMatch.new(released, self)

    def empty? = @entries.empty?

    def fix? = !empty? && @entries.all? { it.change == :patch }

    def version_after(previous) = previous ? previous.after(change) : Version::FIRST

    def notes
      @entries.group_by(&:heading).map { |heading, entries| "### #{heading}\n\n#{entries.join("\n")}\n" }.join("\n")
    end

    private

    def change = Entry::ORDER.fetch(@entries.map(&:rank).max || 0)
  end
end
