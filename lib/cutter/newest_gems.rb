# frozen_string_literal: true

require_relative "listed_release"

module Cutter
  class NewestGems
    def initialize(connection, repository)
      @connection = connection
      @repository = repository
    end

    def to_a
      # A fix to an older version may be the release that GitHub published
      # last, so the highest version counts.
      gems = releases.flat_map { ListedRelease.new(it).gems }.group_by(&:name).values
      gems.filter_map { |versions| versions.max_by(&:version) }.sort_by(&:name)
    end

    private

    def releases
      pages = @connection.request("GET", "repos/#{@repository}/releases?per_page=100").pages(@connection)
      pages.flatten.reject { it.values_at("draft", "prerelease").any? }
    end
  end
end
