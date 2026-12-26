# frozen_string_literal: true

require_relative "committed_version"

module Cutter
  class WrittenVersion
    def initialize(repository, project, news)
      @repository = repository
      @project = project
      @news = news
      @newest = nil
    end

    def to_a = newest.map(&:version)

    def wrote?(stated) = newest.any? { it.in?(stated, @repository) }

    private

    def newest
      @newest ||= commits.reverse.lazy.filter_map { CommittedVersion.of(it, @project) }.first(1)
    end

    def commits
      release = @news.previous
      release ? @repository.commits(release.commit, @news.commit) : []
    end
  end
end
