# frozen_string_literal: true

require_relative "folder_files"
require_relative "read_once"
require_relative "undeclared_files"

module Cutter
  class ProjectFiles
    def initialize(source = UndeclaredFiles, reads = ReadOnce.new)
      @source = source
      @reads = reads
    end

    def under(folder) = FolderFiles.new(@source, @reads, folder)

    def declared = @source.declared

    def none? = @source.none?
  end
end
