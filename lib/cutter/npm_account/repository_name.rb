# frozen_string_literal: true

require_relative "../github/connection"

module Cutter
  module NpmAccount
    class RepositoryName
      UNSEEN = "GitHub shows nobody a repository of that name, so cutter takes the name from the clone. npm compares " \
               "it with the one on GitHub, the letters' case included."

      def initialize(url, project)
        @project = project
        @err = project.console.err
        @connection = GitHub::Connection.new(url, "", @err)
      end

      def to_s
        cloned = @project.name
        found = @connection.request("GET", "repos/#{cloned}").found_json
        return found.fetch("full_name") if found

        # npm takes a private repository's packages too.
        @err.puts(UNSEEN)
        cloned
      end
    end
  end
end
