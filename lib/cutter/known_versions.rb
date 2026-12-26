# frozen_string_literal: true

require_relative "commit_texts"
require_relative "kept_versions"
require_relative "known_files"
require_relative "written_version"

module Cutter
  class KnownVersions
    def initialize(repository, project, news, target)
      @repository = repository
      @news = news
      @target = target
      @written = WrittenVersion.new(repository, project, news)
    end

    def files(&) = KnownFiles.new(@news.commit, @written, &)

    def texts = CommitTexts.new(@repository, @news.commit)

    def stated(source, folder) = source.at(@repository, @news, folder)

    def kept(own) = KeptVersions.new(@news, @target, own, @written)
  end
end
