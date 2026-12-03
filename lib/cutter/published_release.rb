# frozen_string_literal: true

require_relative "line_cut"
require_relative "release_branch"
require_relative "release_lines"
require_relative "tagged"

module Cutter
  class PublishedRelease
    def initialize(env, packages, carriers)
      name = env.fetch("CUTTER_TAG")
      @project = packages.of_tag(name)
      @released = Tagged.new(@project.tag(name), env.fetch("CUTTER_COMMIT"))
      @carrier = carriers.call(@project)
    end

    def outcomes
      # A fix carried is one that released from trunk: a release from a line
      # carries nothing.
      version = @released.version
      return [] unless version && github.on_branch?(@released.commit, ReleaseBranch::TRUNK)

      [*ReleaseLines.new(github, @project).below(version).map { onto(it) },
       *LineCut.new(@carrier, @project).outcome(@released)]
    end

    private

    def github = @carrier.github

    def onto(line) = @carrier.onto(line, @released, github.tested(@carrier.workflow, line.branch, line.tip))
  end
end
