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

    def run(proposals, source, releases) = @told.read { answer(proposals, source, releases) }

    private

    def answer(proposals, source, releases)
      found = released
      return WinGet::Preview.new(releases, source, @step).show(proposals) if found.empty?

      # What a release makes moot shows once it is proposed.
      @told.settle(found) do |release, moot|
        release.propose(proposals, source) { moot.concat(release.moot(releases)) }
      end
    end

    def released = ReleasesOutput.new(@releases).prefixed.map { |prefix, tag| WinGetRelease.new(prefix, tag, @step) }
  end
end
