# frozen_string_literal: true

require_relative "../tree_entry"

module Cutter
  module GitHub
    class TreeListing
      def initialize(connection, repository)
        @connection = connection
        @repository = repository
      end

      def paths(commit) = entries(commit)&.filter_map { |path, entry| path if entry.blob? }

      def entries(commit)
        listing = @connection.request("GET", "#{@repository}/git/trees/#{commit}?recursive=1").json
        # GitHub's REST docs say a recursive listing holds at most 100,000
        # entries and 7 MB, and sets `truncated` past that (checked on
        # 2026-12-06). A listing cut short leaves files out with no sign of
        # which, so none is taken.
        return if listing.fetch("truncated")

        listing.fetch("tree").to_h { [it.fetch("path"), TreeListing.entry(it)] }
      end

      def self.entry(json) = TreeEntry.new(json.fetch("mode"), json.fetch("type"), json.fetch("sha"))
    end
  end
end
