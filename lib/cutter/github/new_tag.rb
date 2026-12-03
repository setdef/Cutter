# frozen_string_literal: true

require "time"

module Cutter
  module GitHub
    class NewTag
      # The account whose name GitHub gives the run's token, as on the record
      # commit.
      TAGGER = { name: "github-actions[bot]", email: "41898282+github-actions[bot]@users.noreply.github.com" }.freeze

      def initialize(connection, repository)
        @connection = connection
        @path = "#{repository}/git"
      end

      def create(name, commit, message, refs = -> { @connection })
        # GitHub takes a tag object from the run's token at any commit, and
        # refuses only the ref where the workflow files differ, so another
        # connection, asked for only then, makes the ref.
        tagger = { **TAGGER, date: Time.now.utc.iso8601 }
        object = post(@connection, "tags", tag: name, message:, object: commit, type: "commit", tagger:).fetch("sha")
        post(refs.call, "refs", ref: "refs/tags/#{name}", sha: object)
      end

      private

      def post(connection, path, **body) = connection.request("POST", "#{@path}/#{path}", body:).json
    end
  end
end
