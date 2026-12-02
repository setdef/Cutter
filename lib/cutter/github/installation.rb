# frozen_string_literal: true

require_relative "connection"

module Cutter
  module GitHub
    class Installation
      # What the build cop pushes with the App's token, and no more.
      PERMISSIONS = { contents: "write", workflows: "write" }.freeze

      def initialize(app, api_url, repository, log)
        @app = app
        @api_url = api_url
        @repository = repository
        @log = log
      end

      def mint
        signed = Connection.new(@api_url, @app.signed, @log)
        id = signed.request("GET", "repos/#{@repository}/installation").json.fetch("id")
        body = { repositories: [@repository.split("/").last], permissions: PERMISSIONS }
        signed.request("POST", "app/installations/#{id}/access_tokens", body:).json.fetch("token")
      end
    end
  end
end
