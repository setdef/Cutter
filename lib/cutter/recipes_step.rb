# frozen_string_literal: true

require_relative "recipes/checked"
require_relative "recipes/publishing"
require_relative "releases_output"

module Cutter
  class RecipesStep
    def initialize(releases, job, step)
      @moot = []
      @releases = ReleasesOutput.new(releases).prefixed.map do |prefix, tag|
        Recipes::Publishing.new(Recipes::PublishedTag.new(prefix, tag), job, step)
      end
    end

    def none? = @releases.empty?

    def checked(supply)
      # @type var stopped: Array[String]
      stopped = []
      Recipes::Checked.new(@releases.map { it.verdicts(supply, stopped) }.reduce({}, :merge), stopped)
    end

    def run(supply, told)
      # An issue for a release closes once the recipes are past it. settle
      # reads the list after it has published every release.
      told.settle(@releases, @moot) { it.problems(supply, @moot) }
    end
  end
end
