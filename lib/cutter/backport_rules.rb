# frozen_string_literal: true

module Cutter
  module BackportRules
    class NewestMinors
      def initialize(count)
        @count = count
      end

      def names(lines, _now) = lines.first(@count)
    end

    class NewestMajors
      def initialize(count)
        @count = count
      end

      def names(lines, _now)
        # The lines come newest first, so each major's first is its newest.
        lines.chunk_while { |newer, older| newer.same_major?(older) }.first(@count).map(&:first)
      end
    end

    class ReleasedWithinDays
      DAY = 86_400

      def initialize(days)
        @days = days
      end

      def names(lines, now) = lines.select { it.released_since?(now - (@days * DAY)) }
    end

    # Each rule by the key that gives it in the settings file.
    BY_KEY = { "newest-minors" => NewestMinors, "newest-majors" => NewestMajors,
               "released-within-days" => ReleasedWithinDays }.freeze

    def self.read(mapping) = mapping.map { |key, count| BY_KEY.fetch(key).new(Integer(count)) }.fetch(0)
  end
end
