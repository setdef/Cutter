# frozen_string_literal: true

require_relative "series"

module Cutter
  class EntryCount
    # What to say of a total, when every entry is under one heading.
    ALL = { 1 => nil, 2 => "both" }.freeze

    def initialize(changes)
      @counts = changes.map(&:heading).tally
    end

    def to_s
      return "no new entry under Unreleased" if @counts.empty?

      "#{total == 1 ? '1 new entry' : "#{total} new entries"} under Unreleased, #{where}"
    end

    private

    def total = @counts.values.sum

    def where
      return [ALL.fetch(total, "all"), "under", @counts.keys.first].compact.join(" ") if @counts.size == 1

      parts = shares
      parts[0] = parts.fetch(0).sub(" under", " of them under")
      Series.new(parts).to_s
    end

    def shares = @counts.map { |heading, count| "#{count == 1 ? 'one' : count} under #{heading}" }
  end
end
