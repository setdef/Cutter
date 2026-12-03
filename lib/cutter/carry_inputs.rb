# frozen_string_literal: true

require_relative "carrier"
require_relative "own_line"
require_relative "packages"
require_relative "published_release"

module Cutter
  class CarryInputs
    def initialize(env)
      @env = env
    end

    def scope(github, clones)
      # A run that published a release from trunk carries it onto every line;
      # a passing run of a line carries what the line lacks.
      kind = @env.fetch("CUTTER_PUBLISHED") == "true" ? PublishedRelease : OwnLine
      kind.new(@env, packages, carriers(github, clones))
    end

    private

    def packages = Packages.from(@env)

    def carriers(github, clones)
      # A workflow's ref is its repository, its path, and the run's ref, such
      # as `acme/invoice/.github/workflows/ci.yml@refs/heads/trunk`.
      workflow = File.basename(@env.fetch("CUTTER_WORKFLOW_REF")[/\A[^@]*/].to_s)
      ->(project) { Carrier.new(github, clones, workflow, project.changelog) }
    end
  end
end
