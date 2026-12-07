# frozen_string_literal: true

require_relative "discovery"
require_relative "stated_files"
require_relative "toggles"

module Cutter
  class UndeclaredFiles
    def initialize
      @found = {}
    end

    def at(github, news, folder)
      # A project that relied on 0.10.1 keeping no file it doesn't list
      # keeps none until finding them is released as a breaking change.
      return StatedFiles.read(github, [], news.commit) unless Toggles.on?(:found_version_files)

      found(github, news, folder)
    end

    def none? = true

    private

    def found(github, news, folder)
      # Found once for each commit a run asks about, so the check of a tag's
      # tree, after the choice of a version commit, asks GitHub nothing more.
      commit = news.commit
      @found.fetch([commit, folder]) do
        @found[[commit, folder]] = StatedFiles.new(commit) { Discovery.new(github, news, folder).stated }
      end
    end
  end
end
