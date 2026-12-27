# frozen_string_literal: true

require "English"
require_relative "github/error"
require_relative "pypi/wheel"
require_relative "release_tag"
require_relative "unpublishable"

module Cutter
  class PyPIRelease
    def initialize(prefix, tag, step)
      @prefix = prefix
      @tag = tag
      @version = ReleaseTag.version(tag)
      @step = step
    end

    def key = "pypi #{@tag}"

    def to_s = @tag

    def publish(artifact, publishing)
      wheels = artifact.of(@prefix) { PyPI::Wheel.new(it) }
      wheels.empty? ? none(artifact) : publishing.problems(wheels, @version)
    rescue GitHub::Error, Unpublishable
      [$ERROR_INFO.to_s]
    end

    private

    def none(artifact)
      text = "#{artifact} holds no .whl file of #{@tag}, or this run didn't upload it"
      return [text] if @prefix.empty?

      # Not every package of a repository has to be one of PyPI's.
      @step.notice("#{text}, so Cutter published nothing of it to PyPI")
      []
    end
  end
end
