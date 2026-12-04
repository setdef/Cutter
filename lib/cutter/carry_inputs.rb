# frozen_string_literal: true

require_relative "caller_workflow"
require_relative "carrier"
require_relative "own_line"
require_relative "published_release"
require_relative "settings"

module Cutter
  class CarryInputs
    def initialize(env)
      @env = env
    end

    def settings(github) = Settings.read(@env, github)

    def scope(packages, github, clones)
      # A run that published a release from trunk carries it onto every line;
      # a passing run of a line carries what the line lacks.
      kind = @env.fetch("CUTTER_PUBLISHED") == "true" ? PublishedRelease : OwnLine
      kind.new(@env, packages, carriers(github, clones))
    end

    private

    def carriers(github, clones)
      workflow = CallerWorkflow.file(@env)
      ->(project) { Carrier.new(github, clones, workflow, project.changelog) }
    end
  end
end
