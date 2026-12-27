# frozen_string_literal: true

require_relative "release_file"

module Cutter
  module GitHub
    class PublishedFiles
      def initialize(connection, repository)
        @connection = connection
        @repository = repository
      end

      def of(tag)
        # GitHub answers this request for a published release alone, never a
        # draft.
        release = @connection.request("GET", "repos/#{@repository}/releases/tags/#{tag}").found_json
        release&.fetch("assets")&.map { ReleaseFile.from(it) }
      end

      def tags
        # A draft has no date, and the newest 100 are more than GitHub runs a
        # release's job again for.
        @connection.request("GET", "repos/#{@repository}/releases?per_page=100").json
                   .select { it["published_at"] }.map { it.fetch("tag_name") }
      end

      def bytes(file) = @connection.download(file.url)
    end
  end
end
