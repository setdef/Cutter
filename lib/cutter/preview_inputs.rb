# frozen_string_literal: true

require_relative "awaiting_preview"
require_relative "branch_projects"
require_relative "branch_release"
require_relative "earlier_release"
require_relative "new_changes"
require_relative "previews"
require_relative "taggable_commit"

module Cutter
  class PreviewInputs
    def initialize(env, github)
      @env = env
      @github = github
      @previews = nil
    end

    def preview = Previews.of(previews)

    def previews
      @previews ||= projects.map { AwaitingPreview.new(NewChanges.at(@github, it, commit), it, taggable, @github) }
    end

    def report(step, err, checkouts)
      preview.report(step)
      held = BranchRelease.new(@env, @github, previews, checkouts).release(step, err)
      held.tell(step) { EarlierRelease.new(@github, previews).finish(step) }
      held
    end

    private

    def commit = @env.fetch("GITHUB_SHA")

    def taggable = TaggableCommit.new(@github, commit)

    def projects = BranchProjects.new(@env.settings.packages, @env.fetch("GITHUB_REF_NAME")).to_a
  end
end
