# frozen_string_literal: true

require_relative "artifact"
require_relative "changelog_file"
require_relative "new_changes"
require_relative "preview"
require_relative "previews"
require_relative "publication"
require_relative "recorded_tag"
require_relative "release"
require_relative "tagged"

module Cutter
  class ReleaseInputs
    def initialize(env, github, packages)
      @env = env
      @github = github
      @packages = packages
      @project = packages.of_tag(env.fetch("GITHUB_REF_NAME"))
    end

    def release
      tag = @project.tag(@env.fetch("GITHUB_REF_NAME"))
      Release.new(tagged: Tagged.new(tag, commit), title:, news: news(@project), publication: publication(tag))
    end

    def preview = Previews.of(@packages.to_a.map { Preview.new(news(it), commit, it) })

    private

    def commit = @env.fetch("GITHUB_SHA")

    def publication(tag) = Publication.new(RecordedTag.new(@github, tag, trunk), artifact)

    def trunk = ChangelogFile.new(@github, @project.changelog, "trunk")

    def title = @project.name || named

    def named
      given = @env.fetch("CUTTER_TITLE")
      given.empty? ? @env.fetch("GITHUB_REPOSITORY").split("/").last.to_s : given
    end

    def artifact = Artifact.new(@env.fetch("CUTTER_ARTIFACT"), @env.fetch("CUTTER_ARTIFACT_PATH"), @github)

    def news(project) = NewChanges.at(@github, project, commit)
  end
end
