# frozen_string_literal: true

require_relative "latest_release"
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
      @news = nil
      @previews = nil
    end

    def preview = Previews.of(previews)

    def previews = @previews ||= news.map { |project, changes| Preview.new(changes, project, taggable) }

    def report(step)
      preview.report(step)
      # A release published before this run whose record or move of stable
      # didn't finish is finished in this run's record step, so that no
      # person has to.
      left = unfinished
      left ? left.report(step) : step.output(published: false, record: false)
    end

    def unfinished = news.lazy.filter_map { |project, changes| latest(project, changes).unfinished }.first

    private

    def commit = @env.fetch("GITHUB_SHA")

    def taggable = TaggableCommit.new(@github, commit)

    def latest(project, news) = LatestRelease.new(@github, project, news)

    def projects = @packages.of_branch(@env.fetch("GITHUB_REF_NAME")).then { it.empty? ? @packages.to_a : it }

    def news
      # Each project's news, the same for the preview and for what is
      # unfinished, so that neither asks GitHub what the other has.
      @news ||= projects.to_h { [it, NewChanges.at(@github, it, commit)] }
    end
  end
end
