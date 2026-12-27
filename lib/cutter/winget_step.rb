# frozen_string_literal: true

require_relative "releases_output"
require_relative "told_releases"
require_relative "unproposed_releases"
require_relative "winget_release"

module Cutter
  class WinGetStep
    def initialize(releases, step, desk)
      @releases = ReleasesOutput.new(releases).prefixed
      @step = step
      @desk = desk
    end

    def run(proposals, source)
      # Not every package of a repository has to be on WinGet.
      wanted = @releases.slice(*proposals.keys).to_h { |prefix, tag| [WinGetRelease.new(tag, @step), prefix] }
      ToldReleases.new(@desk, @step, UnproposedReleases).settle(wanted.keys) do |release|
        release.propose(proposals.fetch(wanted.fetch(release)), source)
      end
    end
  end
end
