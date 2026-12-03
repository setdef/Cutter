# frozen_string_literal: true

require_relative "line_run"
require_relative "release_line"
require_relative "trunk_release"

module Cutter
  class OwnLine
    def initialize(env, packages, carriers)
      @env = env
      @packages = packages
      @carriers = carriers
    end

    def outcomes
      return [] unless @env.fetch("GITHUB_REF_TYPE") == "branch"

      # The run's branch is a line of at most one project.
      @packages.to_a.flat_map { |project| line_of(project)&.then { onto(project, it) } || [] }
    end

    private

    def branch = @env.fetch("GITHUB_REF_NAME")

    def commit = @env.fetch("GITHUB_SHA")

    def line_of(project) = project.line_version(branch)&.then { ReleaseLine.new(branch, commit, it) }

    def onto(project, line)
      carrier = @carriers.call(project)
      released = TrunkRelease.new(carrier.github, project).newest
      return [] unless released && line.below?(released.version || Version::FIRST)

      [LineRun.new(carrier, Integer(@env.fetch("CUTTER_CHECK_RUN_ID"))).outcome(line, released)]
    end
  end
end
