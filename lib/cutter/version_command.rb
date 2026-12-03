# frozen_string_literal: true

require "English"
require_relative "build_version"
require_relative "github/error"
require_relative "packages"
require_relative "preview_inputs"
require_relative "step"
require_relative "trigger"
require_relative "version_record"

module Cutter
  class VersionCommand
    # A missing token's problem names the release step, which this isn't.
    TOKENLESS = "the version step got no GitHub token on standard input"

    def initialize(env, out)
      @env = env
      @step = Step.new(env, out)
      @packages = Packages.from(env)
      @build = BuildVersion.new(@step, env.fetch("GITHUB_SHA"))
    end

    def run(github)
      trigger = Trigger.new(@env, @packages)
      reason = trigger.refusal
      return stop(reason) if reason

      VersionRecord.from(@env).write(named(trigger.notice, github))
      0
    end

    private

    def named(notice, github)
      return @build.none(notice) if notice
      return @build.name(tagged) if @env.fetch("GITHUB_REF_TYPE") == "tag"
      return @build.lost(TOKENLESS) if github.problem

      previewed(github)
    rescue GitHub::Error
      @build.lost($ERROR_INFO.to_s)
    end

    def tagged
      name = @env.fetch("GITHUB_REF_NAME")
      [@packages.of_tag(name).tag(name)].select(&:version)
    end

    def previewed(github)
      previews = PreviewInputs.new(@env, github, @packages).previews
      tags = previews.filter_map(&:releasable)
      previews.one? ? @build.name(tags) : @build.name_each(tags)
    end

    def stop(message)
      @step.error(message)
      @step.summarize(message)
      1
    end
  end
end
