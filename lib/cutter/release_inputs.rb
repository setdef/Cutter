# frozen_string_literal: true

require_relative "artifact"
require_relative "changelog_file"
require_relative "history"
require_relative "new_changes"
require_relative "preview"
require_relative "publication"
require_relative "recorded_tag"
require_relative "release"
require_relative "tag"
require_relative "tagged"

module Cutter
  class ReleaseInputs
    def initialize(env, github)
      @env = env
      @github = github
    end

    def release
      tag = Tag.new(@env.fetch("GITHUB_REF_NAME"))
      Release.new(tagged: Tagged.new(tag, commit), title:, news:, publication: publication(tag))
    end

    def preview = Preview.new(news, commit, @env.fetch("CUTTER_CHANGELOG"))

    private

    def commit = @env.fetch("GITHUB_SHA")

    def publication(tag) = Publication.new(RecordedTag.new(@github, tag, trunk), artifact)

    def trunk = ChangelogFile.new(@github, @env.fetch("CUTTER_CHANGELOG"), "trunk")

    def title
      given = @env.fetch("CUTTER_TITLE")
      given.empty? ? @env.fetch("GITHUB_REPOSITORY").split("/").last.to_s : given
    end

    def artifact = Artifact.new(@env.fetch("CUTTER_ARTIFACT"), @env.fetch("CUTTER_ARTIFACT_PATH"), @github)

    def news
      NewChanges.new(ChangelogFile.new(@github, @env.fetch("CUTTER_CHANGELOG"), commit), History.new(@github, commit))
    end
  end
end
