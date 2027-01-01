# frozen_string_literal: true

require_relative "strays"

module Cutter
  class Packages
    def initialize(lines, changelog)
      @lines = lines
      @changelog = changelog
    end

    def to_a = @lines.map(&:package)

    def followed_by_stable = []

    def of_branch(name) = to_a.select { it.releases_from?(name) }

    def of_tag(name) = to_a.select { it.claims?(name) }.max_by { it.prefix.size } || Strays.new(@changelog, prefixes)

    private

    def prefixes = @lines.map(&:prefix)
  end
end
