# frozen_string_literal: true

module Cutter
  module BackportRules
    def self.newest(items, count)
      # Array#first refuses a count past what a machine word holds, and the
      # settings file may give one.
      items.first(count.clamp(0, items.size))
    end

    class NewestMinors
      def initialize(count)
        @count = count
      end

      def names(lines, _now) = BackportRules.newest(lines, @count)
    end

    class NewestMajors
      def initialize(count)
        @count = count
      end

      def names(lines, _now)
        # The lines come newest first, so each major's first is its newest.
        majors = lines.chunk_while { |newer, older| newer.same_major?(older) }.to_a
        BackportRules.newest(majors, @count).map(&:first)
      end
    end

    class ReleasedWithinDays
      DAY = 86_400

      def initialize(days)
        @days = days
      end

      def names(lines, now) = lines.select { it.released_since?(now - (@days * DAY)) }
    end

    # The rules of each kind that a policy leaves out, by the kind's key.
    DEFAULTS = { "fixed" => [NewestMinors.new(1)], "security" => [NewestMajors.new(2)] }.freeze
    # Each rule by the key that gives it in the settings file.
    BY_KEY = { "newest-minors" => NewestMinors, "newest-majors" => NewestMajors,
               "released-within-days" => ReleasedWithinDays }.freeze

    def self.of(kind, values) = values[kind]&.map { read(it) } || DEFAULTS.fetch(kind)

    def self.read(mapping) = mapping.map { |key, count| BY_KEY.fetch(key).new(Integer(count)) }.fetch(0)
  end
end
