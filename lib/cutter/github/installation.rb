# frozen_string_literal: true

require "time"
require_relative "../expiring_secret"
require_relative "access"
require_relative "connection"
require_relative "error"

module Cutter
  module GitHub
    class Installation
      def initialize(app, api_url, repository, log, permissions: Access::PUSHES)
        @app = app
        @api_url = api_url
        @access = Access.new(repository, permissions)
        @log = log
      end

      def connection(token) = Connection.new(@api_url, token, @log)

      def mint
        signed = connection(@app.signed)
        id = installation_id(signed)
        # GitHub refuses an App that isn't installed on the repository, or a
        # key it doesn't know, the same way in every run.
        path = "app/installations/#{id}/access_tokens"
        answer = signed.request("POST", path, body: @access.body).rejecting.json
        ExpiringSecret.new(answer.fetch("token"), Time.iso8601(answer.fetch("expires_at")))
      end

      private

      def installation_id(signed)
        path = @access.path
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
