# frozen_string_literal: true

require_relative "repository_path"

module Cutter
  module GitHub
    class BranchRef
      HEADS = "refs/heads/"

      def initialize(connection, repository, branch)
        @connection = connection
        @path = "#{repository}/git"
        @branch = branch
        @commit = nil
      end

      def commit
        # In an array, since nil, for no such branch, is an answer to keep too.
        (@commit ||= [@connection.request("GET", "#{@path}/ref/heads/#{encoded}").found_json&.dig("object", "sha")])
          .first
      end

      def create(target) = change("POST", "refs", ref: "#{HEADS}#{@branch}", sha: target)

      def point(target)
        # The branch follows the highest release, which needn't come after
        # the commit it points at, so an update is forced.
        return create(target) unless commit

        change("PATCH", "refs/heads/#{encoded}", sha: target, force: true)
      end

      private

      def encoded
        # A `#` or a `%` in the name would change the path.
        RepositoryPath.new(@branch).to_s
      end

      def change(method, path, **body) = @connection.request(method, "#{@path}/#{path}", body:).check
    end
  end
end
