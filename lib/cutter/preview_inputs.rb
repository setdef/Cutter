# frozen_string_literal: true

require_relative "new_changes"
require_relative "preview"
require_relative "previews"
require_relative "taggable_commit"

module Cutter
  class PreviewInputs
    def initialize(env, github, packages)
      @env = env
      @github = github
      @packages = packages
    end

    def preview = Previews.of(@packages.to_a.map { Preview.new(news(it), it, TaggableCommit.new(@github, commit)) })

    private

    def commit = @env.fetch("GITHUB_SHA")

    def news(project) = NewChanges.at(@github, project, commit)
  end
end
