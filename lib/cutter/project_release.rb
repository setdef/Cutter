# frozen_string_literal: true

require_relative "project_news"
require_relative "release_record"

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

    def news(github) = @news ||= ProjectNews.new(github, @project).at(@tagged.commit, tag)

    def record(github, date, repository_url)
      ReleaseRecord.new(tag:, date:, news: news(github), repository_url:)
    end

    def before(github) = news(github).released&.then { ProjectRelease.new(@project, it) }

    def listed_in?(changelog) = changelog.released?(@tagged.version)
  end
end
