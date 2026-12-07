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
      version = @news.previous&.version
      return [] unless version

      commit = CommitDiscovery.new(@github, @news.commit, @folder)
      commit.stated(commit.stating(version.to_s))
    end
  end
end
