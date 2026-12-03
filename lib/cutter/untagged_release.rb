# frozen_string_literal: true

require_relative "hold"
require_relative "release_inputs"
require_relative "version_record"

module Cutter
  class UntaggedRelease
    def initialize(env, github, project, news, tag)
      @env = env
      @github = github
      @project = project
      @news = news
      @tag = tag
    end

    def release(step, err)
      held = hold
      return held if held

      release = ReleaseInputs.new(@env, @github, @project, @news).release(@tag)
      release.published? ? carry_on(step, release) : prove(step, release, err)
    end

    private

    def hold = VersionRecord.from(@env).problem(@tag, short) || later || other

    def later
      found = @news.later
      return unless found

      Hold.notice("#{found.tag} is on #{found.commit[0, 7]}, which comes after #{short}, so Cutter releases nothing " \
                  "from #{short}: no release comes after a newer one")
    end

    def other
      found = @news.on_commit.find { it.tag.to_s != @tag.to_s }
      Hold.notice("#{found.tag} points at #{short} already, so the run for that tag releases it") if found
    end

    def carry_on(step, release)
      # A rerun of a run that published the release finishes its record, or
      # has nothing left to do.
      return Hold.summary("GitHub has published #{@tag} of #{commit}, and its record is finished.") if release.finished?

      release.finish(step)
      nil
    end

    def prove(step, release, err)
      unproven = release.unproven(@github, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")))
      return Hold.warning(unproven) if unproven

      tagging || publish(step, release, err)
    end

    def tagging
      return if @news.on_commit.any? { it.tag.to_s == @tag.to_s }
      # GitHub refuses the run's token a tag at a commit whose workflow files
      # differ from the default branch's, and only then is the App's token
      # needed.
      return tagging_with_app if @github.workflows_differ?(commit)

      @github.create_tag(@tag.to_s, commit, @tag.to_s)
      nil
    end

    def tagging_with_app
      problem = @github.app_problem
      return Hold.warning(problem) if problem
      return Hold.notice(differing) unless @github.app?

      @github.create_tag_with_app(@tag.to_s, commit, @tag.to_s)
      nil
    end

    def differing
      "the workflow files at #{short} differ from those on the default branch, and GitHub refuses the run's " \
        "token a tag at such a commit, so Cutter releases nothing from #{short}: a later commit's run releases " \
        "its changes, or give the release workflow a GitHub App with the app-id input and the app-private-key secret"
    end

    def publish(step, release, err)
      release.publish(@github, err)
      step.output(published: true, record: true, "record-tag": @tag, "record-commit": commit)
      step.summarize("Published the release #{@tag} of #{commit}, from this run for #{@env.fetch('GITHUB_REF_NAME')}.")
      nil
    end

    def commit = @env.fetch("GITHUB_SHA")

    def short = commit[0, 7].to_s
  end
end
