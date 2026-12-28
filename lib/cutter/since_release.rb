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
      before ? [since(before), *doubt.counted].join("; ") : "#{@changelog} lists nothing under ## [Unreleased]"
    end

    private

    def doubt = match.doubt(@release&.tag, @changelog)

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
