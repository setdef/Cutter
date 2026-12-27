# frozen_string_literal: true

require "json"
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

    def unnamed(tags)
      @step.output(**Step::UNNAMED, versions: versions(tags))
      tags
    end

    private

    # @dynamic step, commit
    attr_reader :step, :commit

    def one(tag)
      version = tag.version
      @step.output(commit: @commit, version:, tag:, versions: versions([tag]))
      @step.summarize("Build #{short} with the version #{version}: it would release as #{tag}.")
      [tag]
    end

    def versions(tags)
      # A build of one package of several looks its version up by the
      # package's tag prefix, and a repository's one project has the empty one.
      JSON.generate(tags.to_h { [it.prefix, it.version.to_s] })
    end

    def short = @commit[0, 7].to_s
  end
end
