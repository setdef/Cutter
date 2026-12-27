# frozen_string_literal: true

require_relative "gem_release"
require_relative "releases_output"
require_relative "told_releases"
require_relative "unpublished_gems"

module Cutter
  class RubyGemsStep
    def initialize(releases, step, desk)
      @releases = ReleasesOutput.new(releases).tags.map { GemRelease.of(it, step) }
      @step = step
      @desk = desk
    end

    def run(files, registry)
      ToldReleases.new(@desk, @step, UnpublishedGems).settle(@releases, [UnpublishedGems::UNREAD.key]) { it.push(files, registry) }
    end
  end
end
