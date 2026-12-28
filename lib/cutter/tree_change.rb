# frozen_string_literal: true

module Cutter
  class TreeChange
    def self.between(github, before, after)
      first, last = [before, after].map { github.entries(it) }
      new(first, last) if first && last
    end

    def self.files(tree) = tree.reject { |_, entry| entry.folder? }

    def initialize(before, after)
      # A folder's object changes with any file in it, which its own entry
      # shows, so a folder is no change of its own.
      @before = TreeChange.files(before)
      @after = TreeChange.files(after)
    end

    def paths = (@before.keys | @after.keys).reject { @before[it]&.key == @after[it]&.key }

    def beyond(allowance) = paths.find { !allowance.allows?(self, it) }

    def rewritten?(path)
      # Only a file in both trees, of the same mode, can have had a line
      # rewritten: an added, deleted, or renamed file, a change of mode, and
      # a submodule moved to another commit change more than a line.
      return false unless @before.key?(path) && @after.key?(path)

      before = @before.fetch(path)
      before.blob? && before.kind == @after.fetch(path).kind
    end

    def rewritten_to?(path, sha) = rewritten?(path) && @after.fetch(path).sha == sha
  end
end
