# frozen_string_literal: true

require_relative "stated_files"
require_relative "undeclared_files"
require_relative "version_entries"
require_relative "version_file"

module Cutter
  class DeclaredFiles
    def self.of(mapping, place)
      # An empty list declares that the project keeps no file, which is
      # another answer than a mapping that says nothing of its files.
      return UndeclaredFiles unless mapping.key?("version-files")

      files = VersionEntries.each(mapping, place) { |entry, at| VersionFile.declared(entry, at) if entry.key?("path") }
      new(files.compact.flatten)
    end

    def initialize(files)
      @files = files
    end

    def declared = @files

    def at(github, news, _search) = StatedFiles.read(github, @files, news.commit)

    def none? = @files.empty?
  end
end
