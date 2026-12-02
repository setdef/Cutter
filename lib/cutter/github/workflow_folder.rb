# frozen_string_literal: true

require "uri"

module Cutter
  module GitHub
    class WorkflowFolder
      PARENT = ".github"
      NAME = "workflows"

      def initialize(connection, repository)
        @connection = connection
        @repository = repository
      end

      def differs?(commit) = entry("?#{URI.encode_www_form(ref: commit)}") != entry("")

      private

      def entry(query)
        # The folder's entry in its parent's listing holds the SHA of its
        # tree, which differs whenever a file under it does. Without a ref,
        # GitHub lists the parent at the default branch's tip.
        listing = @connection.request("GET", "#{@repository}/contents/#{PARENT}#{query}").found_json
        found = listing.find { it["name"] == NAME } if listing.is_a?(Array)
        found&.values_at("type", "sha")
      end
    end
  end
end
