# frozen_string_literal: true

require_relative "backport_rules"
require_relative "ends_of_life"
require_relative "fix"
require_relative "kind_rules"

module Cutter
  class Backports
    def self.read(values)
      # The settings file's keys for the kinds are the kinds' headings.
      kinds = Fix::KINDS.map { |heading, kind| KindRules.new(kind, BackportRules.of(heading.downcase, values)) }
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
