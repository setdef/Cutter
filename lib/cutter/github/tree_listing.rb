# frozen_string_literal: true

module Cutter
  module GitHub
    class TreeListing
      def initialize(connection, repository)
        @connection = connection
        @repository = repository
      end

      def paths(commit)
        # GitHub cuts a recursive listing short past 100,000 entries or
        # 7 MB, and says so in `truncated`. A listing cut short would leave
        # out files with no sign of which, so none is taken.
        listing = @connection.request("GET", "#{@repository}/git/trees/#{commit}?recursive=1").json
        listing.fetch("tree").filter_map { it.fetch("path") if it.fetch("type") == "blob" } unless
          listing.fetch("truncated")
      end
    end
  end
end
