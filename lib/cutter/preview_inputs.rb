# frozen_string_literal: true

require_relative "awaiting_preview"
require_relative "branch_projects"
require_relative "project_news"
require_relative "run_line"
require_relative "taggable_commit"

module Cutter
  class PreviewInputs
    def initialize(env, github)
      @env = env
      @github = github
      @previews = nil
    end

    def previews
      @previews ||= projects.map { preview(it) }
    end

    private

    def preview(project)
      news = ProjectNews.new(@github, project).after(commit)
      AwaitingPreview.new(news, project, taggable(project), @github)
    end

    def commit = @env.fetch("GITHUB_SHA")

    def taggable(project) = TaggableCommit.new(@github, commit, RunLine.new(project, branch))

    def branch = @env.fetch("GITHUB_REF_NAME")

    def projects = BranchProjects.new(@env.settings.packages, branch).to_a
  end
end
