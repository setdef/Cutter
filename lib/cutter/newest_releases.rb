# frozen_string_literal: true

module Cutter
  class NewestReleases
    def initialize(releases)
      # What GitHub says of each release of the repository.
      @releases = releases.reject { it.values_at("draft", "prerelease").any? }
    end

    def of(project)
      # A fix to an older version may be the release that GitHub published
      # last, so the highest version counts.
      versions = @releases.to_h { [it, project.tag(it.fetch("tag_name")).version] }.compact
      versions.max_by { |_, version| version }&.first
    end
  end
end
