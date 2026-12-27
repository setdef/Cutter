# frozen_string_literal: true

require_relative "release"

module Cutter
  module WinGet
    class Releases
      def initialize(connection, repository)
        @connection = connection
        @repository = repository
      end

      def of(prefix) = listed.filter_map { Release.read(it, prefix) }.sort_by(&:version).reverse

      def newest(prefix) = of(prefix).first

      private

      def listed
        # A draft has no date, and the newest 100 are more than GitHub runs a
        # release's job again for.
        @listed ||= @connection.request("GET", "repos/#{@repository}/releases?per_page=100").json
                               .select { it["published_at"] }
      end
    end
  end
end
