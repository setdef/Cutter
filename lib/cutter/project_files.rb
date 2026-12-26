# frozen_string_literal: true

require_relative "read_once"
require_relative "undeclared_files"

module Cutter
  class ProjectFiles
    def initialize(source = UndeclaredFiles, reads = ReadOnce.new)
      @source = source
      @reads = reads
    end

    def at(github, news, folder) = @source.at(@reads.from(github), news, folder)

    def declared = @source.declared

    def none? = @source.none?
  end
end
