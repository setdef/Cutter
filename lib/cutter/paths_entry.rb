# frozen_string_literal: true

require_relative "covered_files"
require_relative "higher_versions"
require_relative "path_pattern"
require_relative "uncovered"
require_relative "version_line"

module Cutter
  class PathsEntry
    def self.read(declaration, place)
      paths = declaration.fetch("paths")
      new(paths, VersionLine.declared(declaration), "#{place}, whose paths are #{paths},")
    end

    def initialize(paths, line, name)
      @pattern = PathPattern.new(paths)
      @line = line
      @name = name
    end

    def paths(texts) = @pattern.in(texts.paths.to_a)

    def lines(_texts) = []

    def stated(texts, kept, claims)
      files = files(texts)
      versions = kept.tries.find { files.stating(it).any? }
      versions ? files.stating(versions, claims) : lacking(texts, kept.before)
    end

    def any?(texts) = files(texts).stating(HigherVersions::ALL).any?

    private

    def files(texts) = CoveredFiles.new(@line, texts, paths(texts))

    def lacking(texts, before)
      # Before a first release, no version says which places are the
      # project's, unless there is none at all.
      return [] if !before && any?(texts)

      [Uncovered.new("#{@name} covers no place that states #{before || 'a version'}")]
    end
  end
end
