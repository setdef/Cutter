# frozen_string_literal: true

require_relative "artifact"
require_relative "changelog_file"
require_relative "new_changes"
require_relative "no_artifact"
require_relative "publication"
require_relative "recorded_tag"
require_relative "release"
require_relative "stable_branch"
require_relative "tagged"

module Cutter
  class ReleaseInputs
    def self.of_tag(env, github, packages)
      name = env.fetch("GITHUB_REF_NAME")
      project = packages.of_tag(name)
      new(env, github, project).release(project.tag(name))
    end

    def initialize(env, github, project, news = NewChanges.at(github, project, env.fetch("GITHUB_SHA")))
      @env = env
      @github = github
      @project = project
      @news = news
    end

    def release(tag) = Release.new(tagged: Tagged.new(tag, commit), title:, news: @news, publication: publication(tag))

    private

    def commit = @env.fetch("GITHUB_SHA")

    def publication(tag) = Publication.new(RecordedTag.new(@github, tag, trunk, stable(tag)), artifact)

    def stable(tag) = StableBranch.new(@github, Tagged.new(tag, commit), @project)

    def trunk = ChangelogFile.new(@github, @project.changelog, "trunk")

    def title = @project.name || named

    def named
      given = @env.fetch("CUTTER_TITLE")
      given.empty? ? @env.fetch("GITHUB_REPOSITORY").split("/").last.to_s : given
    end

    def artifact
      name = @env.fetch("CUTTER_ARTIFACT")
      name.empty? ? NoArtifact.new : Artifact.new(name, @env.fetch("CUTTER_ARTIFACT_PATH"), @github)
    end
  end
end
