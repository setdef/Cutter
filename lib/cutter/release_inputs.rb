# frozen_string_literal: true

require_relative "changelog_file"
require_relative "folder"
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
      tag = project.tag(name)
      # A person's v2.0.0 after pre-releases is released against the
      # releases before it, so a tag's news is that of the tag.
      new(env, github, project, project.news_at(github, env.fetch("GITHUB_SHA"), tag)).release(tag)
    end

    def initialize(env, github, project, news)
      @env = env
      @github = github
      @project = project
      @news = news
    end

    def release(tag, share = WholeArtifact.new(@github))
      Release.new(tagged: Tagged.new(tag, commit), title:, news: @news, publication: publication(tag, share))
    end

    private

    def commit = @env.fetch("GITHUB_SHA")

    def publication(tag, share)
      tree = TaggedFiles.of(tag) { @project.files_at(@github, @news, it) }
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
