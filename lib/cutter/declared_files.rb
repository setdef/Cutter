# frozen_string_literal: true

require_relative "stated_files"
require_relative "undeclared_files"
require_relative "version_file"

module Cutter
  class DeclaredFiles
    def self.of(mapping)
      # An empty list declares that the project keeps no file, which is
      # another answer than a mapping that says nothing of its files.
      return UndeclaredFiles unless mapping.key?("version-files")

      new(VersionFile.list(mapping["version-files"].to_a.select { it.key?("path") }))
    end

    def initialize(files)
      @files = files
    end

    def declared = @files

    def at(github, news, _folder) = StatedFiles.read(github, @files, news.commit)

    def none? = @files.empty?
  end
end
