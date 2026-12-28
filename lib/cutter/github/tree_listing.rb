# frozen_string_literal: true

module Cutter
  module GitHub
    class TreeListing
      # The mode git gives a symbolic link.
      LINK = "120000"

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

        listing.fetch("tree").select { TreeListing.file?(it) }.map { it.fetch("path") }
      end

      def self.file?(entry) = entry.fetch("type") == "blob" && entry.fetch("mode") != LINK
    end
  end
end
