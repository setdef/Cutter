# frozen_string_literal: true

require_relative "release_branch"
require_relative "release_lines"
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
      judged = @judge.judge(github, @project, version)
      living = judged.living.map { |line, kinds| line.line(tips, kinds) }
      [*living.map { onto(it) }, *judged.gone(tips, ReleaseLines.new(tips, @project).below(version))]
    end

    def onto(line) = @carrier.onto(line, @released, line.verdict(github, @carrier.workflow))
  end
end
