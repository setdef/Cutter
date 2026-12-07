# frozen_string_literal: true

module Cutter
  module GitHub
    class TreeListing
      def initialize(connection, repository)
        @connection = connection
        @repository = repository
      end

      def paths(commit)
        listing = @connection.request("GET", "#{@repository}/git/trees/#{commit}?recursive=1").json
        # GitHub's REST docs say a recursive listing holds at most 100,000
        # entries and 7 MB, and sets `truncated` past that (checked on
        # 2026-12-06). A listing cut short leaves files out with no sign of
        # which, so none is taken.
        return if listing.fetch("truncated")

        listing.fetch("tree").filter_map { it.fetch("path") if it.fetch("type") == "blob" }
      end
    end
  end
end
