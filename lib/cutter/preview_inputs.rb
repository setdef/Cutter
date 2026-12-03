# frozen_string_literal: true

require_relative "latest_release"
require_relative "new_changes"
require_relative "preview"
require_relative "previews"
require_relative "taggable_commit"
require_relative "untagged_release"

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

    def unfinished = news.lazy.filter_map { |project, changes| latest(project, changes).unfinished }.first

    def report(step, err)
      preview.report(step)
      candidate = untagged
      return finish(step) unless candidate

      held = candidate.release(step, err)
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

    def untagged
      # One run's outputs and record step hold one release, so a run for a
      # branch releases its commit for one project alone.
      return unless @env.fetch("CUTTER_RELEASE_WITHOUT_TAG") == "true" && previews.one?

      tag = previews.fetch(0).releasable
      project, changes = news.to_a.fetch(0)
      UntaggedRelease.new(@env, @github, project, changes, tag) if tag
    end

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
