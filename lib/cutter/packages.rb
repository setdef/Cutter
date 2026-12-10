# frozen_string_literal: true

require_relative "file_only_settings"
require_relative "package_line"
require_relative "strays"

module Cutter
  class Packages
    def self.read(text, changelog, file_only = FileOnlySettings.new)
      lines = text.lines.map(&:strip).reject(&:empty?)
      form = file_only.tag_form
      lines.empty? ? file_only.sole(changelog) : new(lines.map { PackageLine.read(it, form) }, changelog)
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
