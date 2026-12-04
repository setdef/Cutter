# frozen_string_literal: true

require_relative "package_line"
require_relative "sole_project"
require_relative "strays"

module Cutter
  class Packages
    def self.from(env) = read(env.fetch("CUTTER_PACKAGES"), env.fetch("CUTTER_CHANGELOG"))

    def self.read(text, changelog)
      lines = text.lines.map(&:strip).reject(&:empty?)
      lines.empty? ? SoleProject.new(changelog) : new(lines.map { PackageLine.read(it) }, changelog)
    end

    def initialize(lines, changelog)
      @lines = lines
      @changelog = changelog
    end

    def problem = @lines.lazy.filter_map { it.problem(prefixes) }.first

    def to_a = @lines.map(&:package)

    def of_branch(name) = to_a.select { it.releases_from?(name) }

    def release_branches = prefixes.map { "#{it}release/X.Y" }

    def of_tag(name) = to_a.select { it.claims?(name) }.max_by { it.prefix.size } || Strays.new(@changelog, prefixes)

    private

    def prefixes = @lines.map(&:prefix)
  end
end
