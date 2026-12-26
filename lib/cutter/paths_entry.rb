# frozen_string_literal: true

require_relative "covered_files"
require_relative "higher_versions"
require_relative "path_pattern"
require_relative "uncovered"
require_relative "version_line"

module Cutter
  class PathsEntry
    def initialize(declaration, place)
      paths = declaration.fetch("paths")
      @pattern = PathPattern.new(paths)
      @line = VersionLine.declared(declaration)
      @name = "#{place}, whose paths are #{paths},"
    end

    def paths(texts) = @pattern.in(texts.paths.to_a)

    def stated(texts, kept, claims)
      files = CoveredFiles.new(@line, texts, paths(texts))
      versions = kept.tries.find { files.stating(it).any? }
      versions ? files.stating(versions, claims) : lacking(files, kept.before)
    end

    private

    def lacking(files, before)
      # Before a first release, no version says which places are the
      # project's, unless there is none at all.
      return [] if !before && files.stating(HigherVersions::ALL).any?

      [Uncovered.new("#{@name} covers no place that states #{before || 'a version'}")]
    end
  end
end
