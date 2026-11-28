# frozen_string_literal: true

require "json"
require "net/http"

module Cutter
  module GitHub
    class Error < StandardError; end

    class Response
      NEXT_PAGE = /<([^>]+)>;\s*rel="next"/

      def initialize(request_line, response)
        @request_line = request_line
        @response = response
      end

      def json
        body = @response.body
        raise Error, "GitHub answered #{@response.code} to #{@request_line}: #{body}" unless success?

        JSON.parse(body)
      end

      def found?
        return false if @response.code == "404"

        json
        true
      end

      def file_text
        return unless found?

        # GitHub's contents API gives a file's bytes in Base64.
        json.fetch("content").unpack1("m").force_encoding(Encoding::UTF_8).scrub
      end

      def pages(connection)
        following = NEXT_PAGE.match(@response["link"].to_s)&.[](1)
        [json, *(following ? connection.request("GET", following).pages(connection) : [])]
      end

      private

      def success? = @response.is_a?(Net::HTTPSuccess)
    end
  end
end
