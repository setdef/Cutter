# frozen_string_literal: true

require_relative "claims"
require_relative "covered_lines"
require_relative "stated_file"
require_relative "version_file"

module Cutter
  class CoveredFiles
    def initialize(line, texts, paths)
      @line = line
      @texts = texts
      @paths = paths
    end

    def covered(tries, claims)
      versions = tries.find { stating(it).any? }
      stating(versions, claims) if versions
    end

    def stating(versions, claims = Claims::NONE)
      @paths.map { file(it, CoveredLines.new(@line, versions, claims.files(it))) }.select(&:version)
    end

    private

    def file(path, lines) = StatedFile.new(VersionFile.new(path, lines), @texts[path])
  end
end
