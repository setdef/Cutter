# frozen_string_literal: true

require_relative "connection"
require_relative "error"

module Cutter
  module GitHub
    class Installation
      # What Cutter pushes with the App's token, and no more.
      PERMISSIONS = { contents: "write", workflows: "write" }.freeze

      def initialize(app, api_url, repository, log)
        @app = app
        @api_url = api_url
        @repository = repository
        @log = log
      end

      def connection(token) = Connection.new(@api_url, token, @log)

      def mint
        signed = connection(@app.signed)
        id = installation_id(signed)
        # Without `repositories`, GitHub gives a token for every repository
        # the installation reaches.
        body = { repositories: [@repository.split("/").last], permissions: PERMISSIONS }
        # GitHub refuses an App that isn't installed on the repository, or a
        # key it doesn't know, the same way in every run.
        signed.request("POST", "app/installations/#{id}/access_tokens", body:).rejecting.json.fetch("token")
      end

      private

      def installation_id(signed)
        path = "repos/#{@repository}/installation"
        answer = signed.request("GET", path).rejecting.json
        id = answer["id"] if answer.is_a?(Hash)
        return id if id.is_a?(Integer) && id.positive?

        # The answer's text stays out of the message, which a log shows, and
        # the id is checked because it goes into a path.
        raise Error, "GitHub's answer to GET /#{path} holds no installation ID that is a positive integer"
      end
    end
  end
end
