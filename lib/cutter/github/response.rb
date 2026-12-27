# frozen_string_literal: true

require "json"
require "net/http"
require_relative "body"
require_relative "error"
require_relative "rate_limit"

module Cutter
  module GitHub
    class Response
      NEXT_PAGE = /<([^>]+)>;\s*rel="next"/

      def initialize(request_line, response, failure = Error)
        @request_line = request_line
        @response = response
        @failure = RateLimit.new(response).reached? ? Limited : failure
      end

      def limit = RateLimit.new(@response)

      def rejecting(failure = Rejected) = Response.new(@request_line, @response, failure)

      def json
        check
        body.json
      rescue JSON::ParserError
        # The parser's message quotes the body, and an error shows its cause
        # when something prints it whole.
        raise Error.new("GitHub's answer to #{@request_line} is not JSON", status:), cause: nil
      end

      def check
        raise @failure.answered(@request_line, status) unless success?
      end

      def found?
        return false if missing?

        check
        true
      end

      def found_json = (json if found?)

      def file_bytes = (body.file_bytes if found?)

      def scopes
        # GitHub gives a classic token's scopes with each answer.
        check
        @response["x-oauth-scopes"].to_s.split(/,\s*/)
      end

      def pages(connection)
        following = @response["link"].to_s[NEXT_PAGE, 1]
        [json, *(following ? connection.follow(following).pages(connection) : [])]
      end

      private

      def body = Body.new(@response)

      def status = @response.code.to_i

      def success? = @response.is_a?(Net::HTTPSuccess)

      def missing? = @response.code == "404"
    end
  end
end
