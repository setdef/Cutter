# frozen_string_literal: true

require_relative "dated_news"
require_relative "planned_release"
require_relative "run_artifact"
require_relative "tagged"

module Cutter
  class ReleasePlans
    def initialize(env, github)
      @packages = env.settings.packages
      @github = github
      @artifact = RunArtifact.new(env, github)
    end

    def of(story) = story.names.map { plan(it, story.commit) }

    private

    def plan(name, commit)
      project = @packages.of_tag(name)
      news = DatedNews.new(@github, project, Tagged.new(project.tag(name), commit))
      PlannedRelease.new(@github, news, @artifact.of(project))
    end
  end
end
