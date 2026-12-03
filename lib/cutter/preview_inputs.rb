# frozen_string_literal: true

require_relative "branch_projects"
require_relative "latest_release"
require_relative "new_changes"
require_relative "preview"
require_relative "previews"
require_relative "taggable_commit"
require_relative "untagged_releases"

module Cutter
  class PreviewInputs
    def initialize(env, github, packages)
      @env = env
      @github = github
      @packages = packages
      @previews = nil
    end

    def preview = Previews.of(previews)

    def previews
      # Each project's preview holds its news, the same for what is
      # unfinished, so that neither asks GitHub what the other has.
      @previews ||= projects.map { Preview.new(NewChanges.at(@github, it, commit), it, taggable) }
    end

    def unfinished = previews.lazy.filter_map { LatestRelease.new(@github, it.project, it.news).unfinished }.first

    def report(step, err)
      preview.report(step)
      held = UntaggedReleases.of(@env, @github, previews).release(step, err)
      return unless held

      held.tell(step)
      finish(step)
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

    def projects = BranchProjects.new(@packages, @env.fetch("GITHUB_REF_NAME")).to_a
  end
end
