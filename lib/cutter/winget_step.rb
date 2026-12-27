# frozen_string_literal: true

require_relative "releases_output"
require_relative "told_releases"
require_relative "unproposed_releases"
require_relative "winget_release"

module Cutter
  class WinGetStep
    def initialize(releases, step, desk)
      @told = ToldReleases.new(desk, step, UnproposedReleases)
      @releases = releases
      @step = step
    end

    def run(proposals, source, preview)
      @told.read do
        found = released
        found.empty? ? preview.show(proposals) : @told.settle(found) { it.propose(proposals, source) }
      end
    end

    private

    def released = ReleasesOutput.new(@releases).prefixed.map { |prefix, tag| WinGetRelease.new(prefix, tag, @step) }
  end
end
