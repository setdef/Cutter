# frozen_string_literal: true

require_relative "changelog_file"
require_relative "folder"
require_relative "new_changes"
require_relative "no_artifact"
require_relative "publication"
require_relative "recorded_tag"
require_relative "release"
require_relative "stable_branch"
require_relative "tagged"
require_relative "tagged_files"
require_relative "whole_artifact"

module Cutter
  class ReleaseInputs
    def self.of_tag(env, github)
      name = env.fetch("GITHUB_REF_NAME")
      project = env.settings.packages.of_tag(name)
      new(env, github, project).release(project.tag(name))
    end

    def initialize(env, github, project, news = NewChanges.at(github, project, env.fetch("GITHUB_SHA")))
      @env = env
      @github = github
      @project = project
      @news = news
    end

    def release(tag, share = WholeArtifact.new(@github))
      Release.new(tagged: Tagged.new(tag, commit), title:, news: @news, publication: publication(tag, share),
                  marks_prereleases: @env.settings.mark_prereleases?)
    end

    private

    def commit = @env.fetch("GITHUB_SHA")

    def publication(tag, share)
      tree = TaggedFiles.new(@project.files_at(@github, @news), tag)
      Publication.new(RecordedTag.new(@github, tag, trunk, stable(tag)), artifact(share), tree)
    end

    def stable(tag) = StableBranch.new(@github, Tagged.new(tag, commit), @project)

    def trunk = ChangelogFile.new(@github, @project.changelog, "trunk")

    def title = @project.name || @env.title

    def artifact(share)
      name = @env.fetch("CUTTER_ARTIFACT")
      name.empty? ? NoArtifact.new : share.of(name, Folder.new(@env.fetch("CUTTER_ARTIFACT_PATH")), @project)
    end
  end
end
