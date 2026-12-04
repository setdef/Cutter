# frozen_string_literal: true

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

    def onto(project, version)
      line = ReleaseLine.new(branch, @env.fetch("GITHUB_SHA"), version, [])
      LineOfRun.new(@carriers.call(project), project, line).outcomes(@judge, Integer(@env.fetch("CUTTER_CHECK_RUN_ID")))
    end
  end
end
