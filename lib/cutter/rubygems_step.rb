# frozen_string_literal: true

require_relative "gem_release"
require_relative "releases_output"
require_relative "run_pushes"

module Cutter
  class RubyGemsStep
    def initialize(releases, step, told)
      @releases = ReleasesOutput.new(releases).tags.map { GemRelease.of(it, step) }
      @step = step
      @told = told
    end

    def none? = @releases.empty?

    def run(files, catalog, registry)
      pushes = RunPushes.new(files, catalog, registry)
      settled = @told.settle(@releases) { pushes.push(it) }
      pushes.tell(@step)
      settled
    end
  end
end
