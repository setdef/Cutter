# frozen_string_literal: true

require_relative "commit_texts"
require_relative "coverage"
require_relative "file_search"
require_relative "kept_versions"
require_relative "stated_files"

module Cutter
  class FolderFiles
    def initialize(source, entries, folder)
      @source = source
      @entries = entries
      @folder = folder
    end

    def at(repository, news, target)
      commit = news.commit
      StatedFiles.new(commit) do
        coverage(@source.at(repository, news, FileSearch.new(@folder, target.also)).to_a)
          .of(CommitTexts.new(repository, commit)) { KeptVersions.new(news, target, it) }
      end
    end

    private

    def coverage(own) = Coverage.new(own, @source.none? ? [] : own, @entries)
  end
end
