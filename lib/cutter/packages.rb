# frozen_string_literal: true

require_relative "package_line"
require_relative "project"
require_relative "stray_tag"

module Cutter
  class Packages
    def initialize(text, changelog)
      @lines = text.lines.map(&:strip).reject(&:empty?).map { PackageLine.new(it) }
      @changelog = changelog
    end

    def problem
      prefixes = @lines.map(&:prefix)
      @lines.lazy.filter_map { it.problem(prefixes) }.first
    end

    def to_a = packages.empty? ? [Project.new(@changelog)] : packages

    def of_tag(name)
      return Project.new(@changelog) if packages.empty?

      packages.select { it.claims?(name) }.max_by { it.prefix.size } || stray
    end

    private

    def packages = @lines.map(&:package)

    def stray = Strays.new(@changelog, @lines.map(&:prefix))
  end

  class Strays < Project
    def initialize(changelog, prefixes)
      super(changelog)
      @prefixes = prefixes
    end

    def tag(name) = StrayTag.new(name, @prefixes)
  end
end
