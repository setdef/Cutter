# frozen_string_literal: true

require_relative "exact_versions"
require_relative "commit_discovery"

module Cutter
  class Discovery
    def initialize(github, news, search)
      @github = github
      @news = news
      @search = search
    end

    def stated
      before = @news.previous
      version = before&.version
      before && version ? found(discovery(before.commit), version) : []
    end

    private

    def found(tagged, version)
      commit = discovery(@news.commit)
      kept = ExactVersions.new([version])
      # A file that stated the release before in that release's tree stays
      # found once a person raises it by hand, and one that states it at the
      # commit alone is found too: a manifest added since that release, or
      # one of a release tagged before Cutter wrote its version.
      files = [*tagged.stating(kept), *commit.stating(kept), *commit.moved(@search.also, tagged)].uniq(&:key)
      commit.stated(files).select(&:version)
    end

    def discovery(commit) = CommitDiscovery.new(@github, commit, @search.folder)
  end
end
