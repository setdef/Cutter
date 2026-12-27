# frozen_string_literal: true

require_relative "npm_release"
require_relative "releases_output"
require_relative "told_releases"
require_relative "unpublished_packages"

module Cutter
  class NpmStep
    def initialize(releases, step, desk)
      @releases = ReleasesOutput.new(releases).prefixed.map { |prefix, tag| NpmRelease.new(prefix, tag, step) }
      @step = step
      @desk = desk
    end

    def none? = @releases.empty?

    def run(artifact, publishing)
      ToldReleases.new(@desk, @step, UnpublishedPackages)
                  .settle(@releases, [UnpublishedPackages::UNREAD.key]) { it.publish(artifact, publishing) }
    end
  end
end
