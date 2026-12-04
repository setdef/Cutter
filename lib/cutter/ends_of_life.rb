# frozen_string_literal: true

require "date"

module Cutter
  class EndsOfLife
    def initialize(dates)
      @dates = dates.transform_values { Date.iso8601(it) }
    end

    def over?(line, now)
      # A line's end-of-life date is the last day, in UTC, on which it
      # takes a fix.
      today = now.utc.to_date
      @dates.fetch(line.branch, today) < today
    end
  end
end
