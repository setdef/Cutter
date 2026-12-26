# frozen_string_literal: true

require_relative "commit_texts"
require_relative "coverage"
require_relative "kept_versions"
require_relative "stated_files"

module Cutter
  class FolderFiles
    def initialize(source, entries, folder)
      @source = source
      @entries = entries
      @folder = folder
    end

    def at(repository, news, version)
      commit = news.commit
      StatedFiles.new(commit) do
        own = @source.at(repository, news, @folder).to_a
        coverage(own, KeptVersions.new(news, version, own)).of(CommitTexts.new(repository, commit), declared(own))
      end
    end

    private

    def coverage(own, kept) = Coverage.new(own, @entries, kept)

    def declared(own) = @source.none? ? [] : own
  end
end
