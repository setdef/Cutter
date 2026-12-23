# frozen_string_literal: true

require_relative "awaiting_preview"
require_relative "branch_projects"
require_relative "branch_release"
require_relative "latest_release"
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
      # Each project's preview holds its news, the same for what is
      # unfinished, so that neither asks GitHub what the other has.
      @previews ||= projects.map { AwaitingPreview.new(NewChanges.at(@github, it, commit), it, taggable, @github) }
    end

    def unfinished = previews.lazy.filter_map { LatestRelease.new(@github, it.project, it.news).unfinished }.first

    def report(step, err, checkouts)
      preview.report(step)
      held = BranchRelease.new(@env, @github, previews, checkouts).release(step, err)
      held.tell(step) { finish(step) }
      held
    end

    private

    def finish(step)
      # A release published before this run whose record or move of stable
      # didn't finish is finished in this run's record step, so that no
      # person has to.
      left = unfinished
      left ? left.report(step) : step.output(published: false, record: false)
    end

    def commit = @env.fetch("GITHUB_SHA")

    def taggable = TaggableCommit.new(@github, commit)

    def projects = BranchProjects.new(@env.settings.packages, @env.fetch("GITHUB_REF_NAME")).to_a
  end
end
