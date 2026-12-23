# frozen_string_literal: true

require_relative "draft"

module Cutter
  module GitHub
    class Drafts
      def initialize(connection, repository, tag)
        @connection = connection
        @repository = repository
        @tag = tag
      end

      def discard = left.map { |release| delete(release.fetch("id")) }

      def create(page)
        # A draft takes its assets before anyone can see it, and so does a
        # repository whose releases GitHub keeps immutable once published. No
        # target_commitish: GitHub refuses one from the run's token at a commit
        # whose workflow files differ from the default branch's. GitHub never
        # makes a prerelease the latest release.
        body = { tag_name: @tag, name: page.title, body: page.notes, draft: true, prerelease: page.prerelease? }
        Draft.new(@connection, @repository, @connection.request("POST", "#{@repository}/releases", body:).json)
      end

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
