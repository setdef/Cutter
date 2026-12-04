# frozen_string_literal: true

require_relative "release_branch"
require_relative "release_lines"
require_relative "retired_line"
require_relative "tagged"

module Cutter
  class PublishedRelease
    def initialize(env, packages, judge, carriers)
      name = env.fetch("CUTTER_TAG")
      @project = packages.of_tag(name)
      @released = Tagged.new(@project.tag(name), env.fetch("CUTTER_COMMIT"))
      @judge = judge
      @carrier = carriers.call(@project)
    end

    def outcomes
      # A fix carried is one that released from trunk: a release from a line
      # carries nothing.
      version = @released.version
      return [] unless version && github.on_branch?(@released.commit, ReleaseBranch::TRUNK)

      lines(version, github.line_tips(@project.line_prefix))
    end

    private

    def github = @carrier.github

    def lines(version, tips)
      living = @judge.living(github, @project, version).map { |line, kinds| line.line(tips, kinds) }
      [*living.map { onto(it) }, *retired(ReleaseLines.new(tips, @project).below(version), living)]
    end

    def onto(line) = @carrier.onto(line, @released, line.verdict(github, @carrier.workflow))

    def retired(lines, living)
      kept = living.map(&:branch)
      lines.reject { kept.include?(it.branch) }.map { RetiredLine.new(it) }
    end
  end
end
