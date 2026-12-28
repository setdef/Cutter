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

    def scopes(settings, github, clones)
      judge = LineJudge.new(settings.backports, @now)
      carriers = carriers(settings, github, clones)
      kinds.map { it.new(@env, settings.packages, judge, carriers) }
    end

    private

    def kinds
      # A run that published a release from trunk carries it onto every line.
      # A passing run of a line carries what the line lacks, also once it has
      # released from the line.
      @env.fetch("CUTTER_PUBLISHED") == "true" ? [PublishedReleases, OwnLine] : [OwnLine]
    end

    def carriers(settings, github, clones)
      workflows = CallerWorkflows.of(StepEnv.new(@env, settings), github)
      ->(project) { Carrier.new(github, clones, workflows, project.changelog) }
    end
  end
end
