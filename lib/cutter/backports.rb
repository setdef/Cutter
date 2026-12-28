# frozen_string_literal: true

require_relative "backport_rules"
require_relative "ends_of_life"
require_relative "fix"
require_relative "kind_rules"
require_relative "version"

module Cutter
  class Backports
    def self.read(values)
      # The settings file's keys for the kinds are the kinds' headings.
      kinds = Fix::KINDS.map { |heading, kind| KindRules.new(kind, BackportRules.of(heading.downcase, values)) }
      new(kinds, EndsOfLife.new(values["end-of-life"].to_h), from: values["before-1.0"] ? Version::LOWEST : Version::STABLE)
    end

    def initialize(kinds, ends, from: Version::STABLE)
      @kinds = kinds
      @ends = ends
      # The lowest version that takes fixes.
      @from = from
    end

    DEFAULT = read({}).freeze

    def living(tagged, now)
      lines = mature(tagged)
      chosen = @kinds.to_h { [it.kind, it.names(lines, now)] }
      lines.filter_map { |line| living_line(line, chosen, now) }
    end

    private

    def mature(tagged)
      # A young project leaves a minor version behind with each breaking
      # change, and few would thank it for a branch of each.
      tagged.select { it.version >= @from }
    end

    def living_line(line, chosen, now)
      kinds = chosen.filter_map { |kind, lines| kind if lines.include?(line) }
      [line, kinds] unless kinds.empty? || @ends.over?(line, now)
    end
  end
end
