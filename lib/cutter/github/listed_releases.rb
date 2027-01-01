# frozen_string_literal: true

module Cutter
  module GitHub
    class ListedReleases
      def initialize(connection, repository)
        @connection = connection
        @repository = repository
      end

      def published
        # A draft has no date, and the newest 100 are more than GitHub runs a
        # release's job again for.
        @published ||= @connection.request("GET", "repos/#{@repository}/releases?per_page=100").json
                                  .select { it["published_at"] }
      end
    end
  end
end
