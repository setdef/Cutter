# frozen_string_literal: true

require_relative "ends_of_life"
require_relative "fix"
require_relative "kind_rules"

module Cutter
  class Backports
    # The rules of each kind a mapping leaves out, by the kind's key.
    DEFAULT_RULES = { "fixed" => [{ "newest-minors" => 1 }], "security" => [{ "newest-majors" => 2 }] }.freeze

    def self.read(values)
      # The settings file's keys for the kinds are the kinds' headings.
      kinds = Fix::KINDS.map do |heading, kind|
        key = heading.downcase
        KindRules.new(kind, values.fetch(key) { DEFAULT_RULES.fetch(key) })
      end
      new(kinds, EndsOfLife.new(values["end-of-life"].to_h))
    end

    def initialize(kinds, ends)
      @kinds = kinds
      @ends = ends
    end

    DEFAULT = read({}).freeze

    def living(tagged, now)
      lines = tagged.to_a
      named = @kinds.to_h { [it.kind, it.names(lines, now)] }
      lines.filter_map { |line| living_line(line, named, now) }
    end

    private

    def living_line(line, named, now)
      kinds = named.filter_map { |kind, chosen| kind if chosen.include?(line) }
      [line, kinds] unless kinds.empty? || @ends.over?(line, now)
    end
  end
end
