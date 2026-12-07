# frozen_string_literal: true

require_relative "stated_files"

module Cutter
  class UndeclaredFiles
    def initialize
      @files = []
    end

    def at(github, commit, _news) = StatedFiles.read(github, @files, commit)

    def none? = true
  end
end
