# frozen_string_literal: true

require_relative "covered_files"
require_relative "entry_name"
require_relative "higher_versions"
require_relative "path_pattern"
require_relative "uncovered"
require_relative "version_line"

module Cutter
  class PathsEntry
    def self.read(declaration, place)
      new(declaration.fetch("paths"), VersionLine.declared(declaration), EntryName.new(declaration, place))
    end

    def initialize(paths, line, name)
      @pattern = PathPattern.new(paths)
      @line = line
      @name = name
    end

    # @dynamic name
    attr_reader :name

    def paths(texts) = texts.matching(@pattern)

    def lines(_texts) = []

    def stated(texts, kept, claims)
      covered = files(texts).covered(kept.tries, claims)
      covered ? covered.map { it.of(name) } : lacking(texts, kept.before)
    end

    def any?(texts) = files(texts).stating(HigherVersions::ALL).any?

    private

    def files(texts) = CoveredFiles.new(@line, texts, paths(texts))

    def lacking(texts, before)
      # Before a first release, no version says which places are the
      # project's, unless there is none at all.
      return [] if !before && any?(texts)

      [Uncovered.new(name, "#{name} covers no place that states #{before || 'a version'}", name.sought)]
    end
  end
end
