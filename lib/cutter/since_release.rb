# frozen_string_literal: true

require_relative "changes"
require_relative "entries_since"

module Cutter
  class SinceRelease
    def initialize(changelog, release, late)
      @changelog = changelog
      @release = release
      @late = late
      @match = nil
    end

    def fresh = Changes.new([*match.fresh, *@late.since(@release)])

    def doubted = @late.doubted

    def nothing_new
      return unless fresh.empty?

      before = @release
      return "#{@changelog} lists nothing under ## [Unreleased]" unless before

      [since(before), *match.doubt(before.tag, @changelog).counted].join("; ")
    end

    private

    def match = @match ||= matched

    def matched
      # Before the release's record commit, `## [Unreleased]` still lists
      # what the release listed. After it, every entry there is new.
      before = @release
      return @changelog.since(@changelog.at(before.commit)) if before && !@changelog.released?(before.version)

      EntriesSince.nothing(@changelog.changes)
    end

    def since(before) = "#{@changelog} lists nothing new since #{before.tag}"
  end
end
