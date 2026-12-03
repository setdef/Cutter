# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "packages"
require_relative "preview_inputs"
require_relative "step"
require_relative "trigger"
require_relative "version_record"

module Cutter
  class VersionCommand
    def initialize(env, out)
      @env = env
      @out = out
      @step = Step.new(env, out)
      @packages = Packages.from(env)
    end

    def run(github)
      trigger = Trigger.new(@env, @packages)
      reason = trigger.refusal
      return stop(reason) if reason

      notice = trigger.notice
      tags = notice ? passed(notice) : named(github)
      VersionRecord.from(@env).write(tags)
      0
    end

    private

    def named(github)
      return tagged if @env.fetch("GITHUB_REF_TYPE") == "tag"
      # A missing token's problem names the release step, which this isn't.
      return lost("the version step got no GitHub token on standard input") if github.problem

      previewed(github)
    rescue GitHub::Error
      lost($ERROR_INFO.to_s)
    end

    def lost(why)
      message = "#{why}; the build carries no new version, and this run releases none"
      @step.note(message, message)
      unnamed([])
    end

    def tagged
      tag = @packages.of_tag(name).tag(name)
      tag.version ? one(tag) : none
    end

    def previewed(github)
      previews = PreviewInputs.new(@env, github, @packages).previews
      tags = previews.filter_map(&:releasable)
      return one(tags.fetch(0)) if previews.one? && tags.one?

      tags.each { @step.summarize("#{short} would release as #{it}.") }
      tags.empty? ? none : unnamed(tags)
    end

    def one(tag)
      @step.output(commit:, version: tag.version, tag:)
      @step.summarize("Build #{short} with the version #{tag.version}: it would release as #{tag}.")
      [tag]
    end

    def none
      @step.summarize("#{short} would release no new version: build it with the version it has.")
      unnamed([])
    end

    def unnamed(tags)
      @step.output(Step::UNNAMED)
      tags
    end

    def passed(notice)
      @step.summarize(notice)
      unnamed([])
    end

    def stop(message)
      @step.error(message)
      @step.summarize(message)
      1
    end

    def commit = @env.fetch("GITHUB_SHA")

    def short = commit[0, 7].to_s

    def name = @env.fetch("GITHUB_REF_NAME")
  end
end
