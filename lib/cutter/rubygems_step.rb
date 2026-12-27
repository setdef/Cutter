# frozen_string_literal: true

require_relative "gem_release"
require_relative "releases_output"

module Cutter
  class RubyGemsStep
    def initialize(releases, step, told)
      @releases = ReleasesOutput.new(releases).tags.map { GemRelease.of(it, step) }
      @told = told
    end

    def none? = @releases.empty?

    def run(files, registry) = @told.settle(@releases) { it.push(files, registry) }
  end
end
