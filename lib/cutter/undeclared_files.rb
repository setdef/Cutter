# frozen_string_literal: true

require_relative "stated_files"

module Cutter
  class UndeclaredFiles
    def initialize
      @files = []
    end

    def at(github, news, _folder) = StatedFiles.read(github, @files, news.commit)

    def none? = true
  end
end
