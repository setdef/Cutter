# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "npm/problem"
require_relative "npm/refusal"
require_relative "npm/unreadable"
require_relative "release_tag"

module Cutter
  class NpmRelease
    def initialize(prefix, tag, step)
      @prefix = prefix
      @tag = tag
      @version = ReleaseTag.version(tag)
      @step = step
    end

    def key = "npm #{@tag}"

    def to_s = @tag

    def publish(artifact, publishing)
      packages = artifact.packages(@prefix)
      packages.empty? ? none(artifact) : publishing.problems(packages, @version)
    rescue GitHub::Error, Npm::Refusal, Npm::Unreadable
      [Npm::Problem.new($ERROR_INFO.to_s)]
    end

    private

    def none(artifact)
      text = "#{artifact} holds no .tgz file of #{@tag}, or this run didn't upload it"
      return [Npm::Problem.new(text)] if @prefix.empty?

      # Not every package of a repository has to be one of npm's.
      @step.notice("#{text}, so Cutter published nothing of it to npm")
      []
    end
  end
end
