# frozen_string_literal: true

require_relative "../commit_object"
require_relative "new_commit"
require_relative "tree_listing"

module Cutter
  module GitHub
    module CommitReads
      def commit(sha)
        json = get("git/commits/#{sha}").json
        CommitObject.new(sha, json.fetch("message"), json.fetch("parents").map { it.fetch("sha") })
      end

      def create_commit(parent, message, files)
        NewCommit.new(connection, repository, parent).create(message, files)
      end

      def entries(commit) = TreeListing.new(connection, repository).entries(commit)
    end
  end
end
