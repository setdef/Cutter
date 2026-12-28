# frozen_string_literal: true

require_relative "folder"
require_relative "no_artifact"
require_relative "publication"
require_relative "recorded_tag"
require_relative "release"
require_relative "tagged"
require_relative "tagged_files"
require_relative "whole_artifact"

module Cutter
  class ReleaseInputs
    def self.of_tag(env, github)
      name = env.fetch("GITHUB_REF_NAME")
      project = env.settings.packages.of_tag(name)
      tagged = Tagged.new(project.tag(name), env.fetch("GITHUB_SHA"))
      # A person's v2.0.0 after pre-releases is released against the
      # releases before it, so a tag's news is that of the tag.
      new(env, github, project, project.news_at(github, tagged.commit, tagged.tag)).release(tagged)
    end

    def initialize(env, github, project, news)
      @env = env
      @github = github
      @project = project
      @news = news
    end

    def tree(tag) = TaggedFiles.new(@project.files_at(@github, @news, tag), tag)

    def release(tagged, share = WholeArtifact.new(@github), tree = tree(tagged.tag))
      recorded = RecordedTag.of(@github, tagged, @project)
      Release.new(tagged:, title:, news: @news, publication: Publication.new(recorded, artifact(share), tree))
    end

    private

    def title = @project.name || @env.title

    def artifact(share)
      name = @env.fetch("CUTTER_ARTIFACT")
      name.empty? ? NoArtifact.new : share.of(name, Folder.new(@env.fetch("CUTTER_ARTIFACT_PATH")), @project)
    end
  end
end
