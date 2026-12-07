# frozen_string_literal: true

require_relative "discovery"
require_relative "stated_files"

module Cutter
  class UndeclaredFiles
    def initialize
      @found = {}
    end

    def at(github, news, folder)
      # Found once for each commit a run asks about, so the check of a tag's
      # tree, after the choice of a version commit, asks GitHub nothing more.
      commit = news.commit
      @found.fetch([commit, folder]) do
        @found[[commit, folder]] = StatedFiles.new(commit) do
          Discovery.new(github, commit, folder).stating(news.previous_version)
        end
      end
    end

    def none? = true
  end
end
