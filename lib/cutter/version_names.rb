# frozen_string_literal: true

require "English"
require_relative "build_version"
require_relative "github/error"
require_relative "preview_inputs"

module Cutter
  class VersionNames
    # A missing token's problem names the release step, which this isn't.
    TOKENLESS = "the version step got no GitHub token on standard input"

    def initialize(env, step)
      @env = env
      @build = BuildVersion.new(step, env.fetch("GITHUB_SHA"))
    end

    def tags(notice, github)
      return @build.none(notice) if notice
      return @build.name(tagged) if @env.fetch("GITHUB_REF_TYPE") == "tag"
      return @build.lost(TOKENLESS) if github.problem

      previewed(github)
    rescue GitHub::Error
      @build.lost($ERROR_INFO.to_s)
    end

    private

    def tagged
      name = @env.fetch("GITHUB_REF_NAME")
      [@env.settings.packages.of_tag(name).tag(name)].select(&:version)
    end

    def previewed(github)
      previews = PreviewInputs.new(@env, github).previews
      tags = previews.filter_map(&:releasable)
      previews.one? ? @build.name(tags) : @build.name_each(tags)
    end
  end
end
