# frozen_string_literal: true

require_relative "tagged_commit"

module Cutter
  module GitHub
    class ReleaseRuns
      def initialize(connection, repository, listing)
        @connection = connection
        @repository = repository
        @listing = listing
      end

      def of(tag)
        commit = TaggedCommit.new(get("commits/#{tag}").json)
        # GitHub lists a run under the commit that started it, so none under a
        # commit that Cutter made in a run.
        maker = commit.maker_of(tag)
        return @listing.releasing(head_sha: commit.sha, per_page: 100) unless maker

        [get("actions/runs/#{maker}").found_json].compact
      end

      private

      def get(path) = @connection.request("GET", "#{@repository}/#{path}")
    end
  end
end
