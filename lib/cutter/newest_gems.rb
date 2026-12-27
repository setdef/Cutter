# frozen_string_literal: true

require_relative "listed_release"
require_relative "newest_releases"
require_relative "release_tag"

module Cutter
  class NewestGems
    def initialize(releases, projects)
      @releases = NewestReleases.new(releases)
      @projects = projects
    end

    def to_a = @projects.flat_map { gems(it) }.sort_by(&:name)

    private

    def gems(project)
      release = @releases.of(project) or return []
      ListedRelease.new(release, ReleaseTag.version(release.fetch("tag_name"))).gems
    end
  end
end
