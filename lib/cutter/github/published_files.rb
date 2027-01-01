# frozen_string_literal: true

require "time"
require_relative "release_file"

module Cutter
  module GitHub
    class PublishedFiles
      def initialize(connection, repository)
        @connection = connection
        @repository = repository
        @found = {}
      end

      def of(tag) = release(tag)&.fetch("assets")&.map { ReleaseFile.from(it) }

      def published_at(tag) = Time.iso8601(release(tag).to_h.fetch("published_at"))

      def tags
        # A draft has no date, and the newest 100 are more than GitHub runs a
        # release's job again for.
        @connection.request("GET", "repos/#{@repository}/releases?per_page=100").json
                   .select { it["published_at"] }.map { it.fetch("tag_name") }
      end

      def bytes(file) = @connection.download(file.url)

      private

      def release(tag)
        # GitHub answers this request for a published release alone, never a
        # draft.
        @found[tag] ||= @connection.request("GET", "repos/#{@repository}/releases/tags/#{tag}").found_json
      end
    end
  end
end
