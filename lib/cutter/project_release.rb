# frozen_string_literal: true

require_relative "release_branch"
require_relative "release_record"
require_relative "stable_branch"
require_relative "tip_tree"

module Cutter
  class ProjectRelease
    def initialize(project, tagged)
      @project = project
      @tagged = tagged
      @news = nil
    end

    # @dynamic project, tagged
    attr_reader :project, :tagged

    def tag = @tagged.tag

    def branch(github) = ReleaseBranch.new(github, tag, @tagged.commit)

    def news(github) = @news ||= @project.news_at(github, @tagged.commit, tag)

    def files_at(github, checkout)
      # What the files on a branch state, whatever came after the release.
      @project.files_at(TipTree.new(github, checkout), @project.news_at(github, checkout.tip, tag), tag)
    end

    def record(github, date, repository_url)
      ReleaseRecord.new(tag:, date:, news: news(github), repository_url:)
    end

    def before(github) = news(github).released&.then { ProjectRelease.new(@project, it) }

    def listed_in?(changelog) = changelog.released?(@tagged.version)

    def stable(github) = StableBranch.new(github, @tagged, @project)
  end
end
