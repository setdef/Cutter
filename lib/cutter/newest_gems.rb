# frozen_string_literal: true

require_relative "listed_release"

module Cutter
  class NewestGems
    def initialize(releases, projects)
      @releases = releases.reject { it.values_at("draft", "prerelease").any? }
      @projects = projects
    end

    def to_a = @projects.filter_map { newest(it) }.flat_map(&:gems).sort_by(&:name)

    private

    def newest(project)
      # A fix to an older version may be the release that GitHub published
      # last, so the highest version counts.
      listed = @releases.filter_map do |release|
        project.tag(release.fetch("tag_name")).version&.then { ListedRelease.new(release, it) }
      end
      listed.max_by(&:version)
    end
  end
end
