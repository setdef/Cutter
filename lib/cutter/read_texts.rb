# frozen_string_literal: true

module Cutter
  class ReadTexts
    def initialize(github)
      @github = github
      @texts = {}
    end

    # A file found is read once to find it, and once more to compare it, so
    # the second read is answered from the first.
    def tree(commit) = @github.tree(commit)

    def file(path, commit) = @texts.fetch([path, commit]) { @texts[[path, commit]] = @github.file(path, commit) }
  end
end
