# frozen_string_literal: true

require_relative "recipes/publishing"
require_relative "releases_output"

module Cutter
  class RecipesStep
    def initialize(releases, job, step)
      @releases = ReleasesOutput.new(releases).prefixed.map do |prefix, tag|
        Recipes::Publishing.new(Recipes::PublishedTag.new(prefix, tag), job, step)
      end
    end

    def none? = @releases.empty?

    def run(releases, place, told) = told.settle(@releases) { it.problems(releases, place) }
  end
end
