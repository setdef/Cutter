# frozen_string_literal: true

require_relative "folder_files"
require_relative "project_entries"
require_relative "read_once"
require_relative "undeclared_files"

module Cutter
  class ProjectFiles
    def initialize(source = UndeclaredFiles, entries = ProjectEntries.new, reads = ReadOnce.new)
      @source = source
      @entries = entries
      @reads = reads
    end

    def through(github) = @reads.from(github)

    def under(folder) = FolderFiles.new(@source, @entries, folder)

    def declared = @source.declared

    def entries = @entries.names

    def none? = @source.none? && @entries.none?
  end
end
