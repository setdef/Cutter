# frozen_string_literal: true

require_relative "caller_workflows"
require_relative "carrier"
require_relative "line_judge"
require_relative "own_line"
require_relative "published_releases"
require_relative "settings"
require_relative "step_env"

module Cutter
  class CarryInputs
    def initialize(env, now)
      @env = env
      @now = now
    end

    def settings(github) = Settings.read(@env, github)

    def scope(settings, github, clones)
      # A run that published a release from trunk carries it onto every line;
      # a passing run of a line carries what the line lacks.
      kind = @env.fetch("CUTTER_PUBLISHED") == "true" ? PublishedReleases : OwnLine
      kind.new(@env, settings.packages, LineJudge.new(settings.backports, @now), carriers(settings, github, clones))
    end

    private

    def carriers(settings, github, clones)
      workflows = CallerWorkflows.of(StepEnv.new(@env, settings), github)
      ->(project) { Carrier.new(github, clones, workflows, project.changelog) }
    end
  end
end
