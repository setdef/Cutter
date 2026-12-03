# frozen_string_literal: true

require_relative "step"

module Cutter
  class BuildVersion
    def initialize(step, commit)
      @step = step
      @commit = commit
    end

    def name(tags) = tags.one? ? one(tags.fetch(0)) : name_each(tags)

    def name_each(tags)
      return none if tags.empty?

      # One output can't hold several packages' versions.
      tags.each { @step.summarize("#{short} would release as #{it}.") }
      unnamed(tags)
    end

    def none(why = "#{short} would release no new version: build it with the version it has.")
      @step.summarize(why)
      unnamed([])
    end

    def lost(why)
      message = "#{why}; the build carries no new version, and this run releases none"
      @step.warning(message)
      none(message)
    end

    private

    def one(tag)
      version = tag.version
      @step.output(commit: @commit, version:, tag:)
      @step.summarize("Build #{short} with the version #{version}: it would release as #{tag}.")
      [tag]
    end

    def unnamed(tags)
      @step.output(Step::UNNAMED)
      tags
    end

    def short = @commit[0, 7].to_s
  end
end
