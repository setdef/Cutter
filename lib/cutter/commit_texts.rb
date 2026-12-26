# frozen_string_literal: true

require_relative "stated_file"

module Cutter
  class CommitTexts
    def initialize(github, commit)
      @github = github
      @commit = commit
      @texts = {}
    end

    def paths = @github.tree(@commit)

    def stated(files) = files.map { StatedFile.new(it, self[it.path]) }

    def [](path) = @texts.fetch(path) { @texts[path] = @github.file(path, @commit) }
  end
end
