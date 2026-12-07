# frozen_string_literal: true

module Cutter
  module GitHub
    class Drafts
      def initialize(connection, repository, tag)
        @connection = connection
        @repository = repository
        @tag = tag
      end

      def discard = left.map { |release| delete(release.fetch("id")) }

      private

      def left
        # A draft is no release that GitHub finds by its tag, so the list of
        # every release is where to look. GitHub lists drafts only to a token
        # with push access.
        pages = @connection.request("GET", "#{@repository}/releases?per_page=100").pages(@connection)
        pages.flatten.select { |release| release.fetch("draft") && release.fetch("tag_name") == @tag }
      end

      def delete(id)
        @connection.request("DELETE", "#{@repository}/releases/#{id}").check
        id
      end
    end
  end
end
