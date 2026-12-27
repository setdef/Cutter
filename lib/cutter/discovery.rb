# frozen_string_literal: true

require_relative "commit_discovery"

module Cutter
  class Discovery
    def initialize(github, news, folder)
      @github = github
      @news = news
      @folder = folder
    end

    def stated
      before = @news.previous
      version = before&.version
      before && version ? found(before.commit, version) : []
    end

    private

    def found(tagged, version)
      commit = discovery(@news.commit)
      # A file that stated the release before in that release's tree stays
      # found once a person raises it by hand, and one that states it at the
      # commit alone is found too: a manifest added since that release, or
      # one of a release tagged before Cutter wrote its version.
      # The commit's files state an older version when no branch holds the
      # commit that wrote the release before.
      written = [version, @news.written&.version].compact.uniq
      files = [*discovery(tagged).stating(version.to_s), *written.flat_map { commit.stating(it.to_s) }].uniq(&:key)
      commit.stated(files).select(&:version)
    end

    def discovery(commit) = CommitDiscovery.new(@github, commit, @folder)
  end
end
