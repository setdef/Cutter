# frozen_string_literal: true

require_relative "line_run"
require_relative "retired_line"
require_relative "trunk_release"

module Cutter
  class LineOfRun
    def initialize(carrier, project, line)
      @carrier = carrier
      @project = project
      @line = line
    end

    def outcomes(judge, own)
      released = TrunkRelease.new(github, @project).newest
      trunk = released&.version
      return [] unless released && trunk && @line.below?(trunk)

      [carried(judge.judge(github, @project, trunk), released, own)]
    end

    private

    def github = @carrier.github

    def carried(judged, released, own)
      kinds = judged.kinds_of(@line.branch)
      kinds ? LineRun.new(@carrier, own).outcome(@line.taking(kinds), released) : RetiredLine.new(@line)
    end
  end
end
