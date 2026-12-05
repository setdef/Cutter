# frozen_string_literal: true

require_relative "discovery"
require_relative "read_texts"
require_relative "stated_files"

module Cutter
  class FoundFiles
    def initialize(folder)
      @folder = folder
      @at = {}
    end

    def at(github, commit, news)
      # One discovery for each commit a run asks about, so the check of a
      # tag's tree, after the choice of a version commit, asks nothing more.
      @at.fetch(commit) do
        read = ReadTexts.new(github)
        @at[commit] = StatedFiles.new(read, FoundList.new(Discovery.new(read, commit, news, @folder)), commit)
      end
    end
  end
end
