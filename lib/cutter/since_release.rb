# frozen_string_literal: true

require_relative "changes"
require_relative "entry_count"

module Cutter
  class SinceRelease
    def initialize(changelog, release)
      @changelog = changelog
      @release = release
      @match = nil
    end

    def fresh = match.fresh

    def doubt = match.doubt(@release&.tag, @changelog)

    def described = [EntryCount.new(fresh).to_s, *doubt.counted].join(". ")

    def nothing_new
      return unless fresh.empty?

      before = @release
      before ? [since(before), *doubt.counted].join("; ") : "#{@changelog} lists nothing under ## [Unreleased]"
    end

    private

    def match = @match ||= @changelog.changes.against(released)

    def released
      # Before the release's record commit, `## [Unreleased]` still lists
      # what the release listed. After it, every entry there is new.
      before = @release
      return @changelog.at(before.commit).changes if before && !@changelog.released?(before.version)

      Changes.new([])
    end

    def since(before) = "#{@changelog} lists nothing new since #{before.tag}"
  end
end
