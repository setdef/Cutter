# frozen_string_literal: true

require_relative "stated_files"

module Cutter
  class DeclaredFiles
    def initialize(files)
      @files = files
    end

    def at(github, commit, _news) = StatedFiles.new(github, @files, commit)
  end
end
