# frozen_string_literal: true

require "time"

module Cutter
  module GitHub
    class NewTag
      # The account whose name GitHub gives the run's token, as on the record
      # commit.
      TAGGER = { name: "github-actions[bot]", email: "41898282+github-actions[bot]@users.noreply.github.com" }.freeze

      def initialize(connection, repository, refs = -> { connection })
        @connection = connection
        @path = "#{repository}/git"
        # GitHub takes a tag object from the run's token at any commit, and
        # refuses only the ref where the workflow files differ, so another
        # connection, asked for only then, may make the ref.
        @refs = refs
      end

      def create(name, commit)
        # The message is the tag's name, as `git tag -a v0.4.0 -m v0.4.0`
        # makes it in the guide to releasing by hand.
        tagger = { **TAGGER, date: Time.now.utc.iso8601 }
        object = post(@connection, "tags", tag: name, message: name, object: commit, type: "commit", tagger:)
        post(@refs.call, "refs", ref: "refs/tags/#{name}", sha: object.fetch("sha"))
      end

      private

      def post(connection, path, **body) = connection.request("POST", "#{@path}/#{path}", body:).json
    end
  end
end
