# frozen_string_literal: true

require "json"
require_relative "line_of_run"
require_relative "release_line"

module Cutter
  class OwnLine
    def initialize(env, packages, judge, carriers)
      @env = env
      @packages = packages
      @judge = judge
      @carriers = carriers
    end

    def outcomes
      return [] unless @env.fetch("GITHUB_REF_TYPE") == "branch"

      # The run's branch is a line of at most one project.
      @packages.to_a.flat_map { |project| project.line_version(branch)&.then { onto(project, it) } || [] }
    end

    private

    def branch = @env.fetch("GITHUB_REF_NAME")

    def tip(project)
      # A run that released from the line tested Cutter's commit, which it
      # pushed there, and not the commit that started it.
      released(project) || @env.fetch("GITHUB_SHA")
    end

    def released(project)
      return unless @env.fetch("CUTTER_PUBLISHED") == "true"

      JSON.parse(@env.fetch("CUTTER_RELEASES")).dig(project.line_prefix, "commit")
    end

    def onto(project, version)
      line = ReleaseLine.new(branch, tip(project), version, [])
      LineOfRun.new(@carriers.call(project), project, line).outcomes(@judge, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")))
    end
  end
end
