# frozen_string_literal: true

require_relative "stated_file"

module Cutter
  class CommitTexts
    def initialize(github, commit)
      @github = github
      @commit = commit
      @texts = {}
      @matches = {}
    end

    def paths = @github.tree(@commit)

    def matching(pattern)
      # Every package has the same patterns, but for one with its name in it,
      # and a tree may hold 100,000 files.
      @matches.fetch(pattern.to_s) { |glob| @matches[glob] = pattern.in(paths.to_a) }
    end

    def stated(files) = files.map { StatedFile.new(it, self[it.path]) }

    def [](path) = @texts.fetch(path) { @texts[path] = @github.file(path, @commit) }
  end
end
