# frozen_string_literal: true

require_relative "gem_release"
require_relative "releases_output"
require_relative "run_pushes"
require_relative "waiting_gems"

module Cutter
  class RubyGemsStep
    def initialize(releases, step, told, now = Time.now)
      @releases = ReleasesOutput.new(releases).tags.map { GemRelease.of(it, step) }
      @step = step
      @told = told
      @now = now
    end

    def none? = @releases.empty?

    def run(files, catalog, registry)
      pushes = RunPushes.new(files, catalog, registry)
      settled = @told.settle(@releases) { pushes.push(it) }
      tell(pushes, files)
      settled
    end

    private

    def tell(pushes, files)
      pushes.tell(@step)
      since = @now - WaitingGems::PATIENCE
      @step.output(waiting: true) if pushes.waiting.any? { files.published_at(it.to_s) > since }
    end
  end
end
