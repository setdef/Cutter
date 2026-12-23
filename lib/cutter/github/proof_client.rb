# frozen_string_literal: true

require_relative "../commit_object"
require_relative "client"
require_relative "tree_listing"

module Cutter
  module GitHub
    class ProofClient < Client
      def commit(sha)
        json = get("git/commits/#{sha}").json
        CommitObject.new(sha, json.fetch("message"), json.fetch("parents").map { it.fetch("sha") })
      end

      def entries(commit) = TreeListing.new(connection, repository).entries(commit)
    end
  end
end
