# frozen_string_literal: true

require_relative "caller_workflow"
require_relative "carrier"
require_relative "line_judge"
require_relative "own_line"
require_relative "published_releases"
require_relative "settings"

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
      kind.new(@env, settings.packages, LineJudge.new(settings.backports, @now), carriers(github, clones))
    end

    private

    def carriers(github, clones)
      workflow = CallerWorkflow.file(@env)
      ->(project) { Carrier.new(github, clones, workflow, project.changelog) }
    end
  end
end
