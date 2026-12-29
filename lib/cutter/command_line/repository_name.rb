# frozen_string_literal: true

module Cutter
  module CommandLine
    class RepositoryName
      UNSEEN = "GitHub shows cutter no repository of that name, so cutter takes the name from the clone. %s compares " \
               "it with the one on GitHub, the letters' case included."

      def initialize(connection, project, channel)
        @project = project
        @channel = channel
        @err = project.console.err
        @connection = connection
      end

      def to_s
        cloned = @project.name
        found = @connection.request("GET", "repos/#{cloned}").found_json
        return found.fetch("full_name") if found

        # npm and PyPI take the packages of a private repository too, which only
        # some logins see.
        @err.puts(format(UNSEEN, @channel))
        cloned
      end
    end
  end
end
