# frozen_string_literal: true

require_relative "releases_output"
require_relative "told_releases"
require_relative "unproposed_releases"
require_relative "winget/preview"
require_relative "winget_release"

module Cutter
  class WinGetStep
    def initialize(releases, step, desk)
      @told = ToldReleases.new(desk, step, UnproposedReleases)
      @releases = releases
      @step = step
    end

    def run(proposals, source, releases)
      @told.read do
        found = released
        next WinGet::Preview.new(releases, source, @step).show(proposals) if found.empty?

        @told.settle(found, moot(found, proposals, releases)) { it.propose(proposals, source) }
      end
    end

    private

    def moot(found, proposals, releases) = found.flat_map { it.moot(proposals, releases) }

    def released = ReleasesOutput.new(@releases).prefixed.map { |prefix, tag| WinGetRelease.new(prefix, tag, @step) }
  end
end
