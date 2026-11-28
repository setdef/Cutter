# frozen_string_literal: true

require "json"
require "net/http"
require_relative "error"
require_relative "file_content"

module Cutter
  module GitHub
    class Response
      NEXT_PAGE = /<([^>]+)>;\s*rel="next"/

      def initialize(request_line, response)
        @request_line = request_line
        @response = response
      end

      def json
        check
        JSON.parse(@response.body)
      end

      def check
        # The body stays out of the message, since a message gets written to
        # a log that other people read.
        raise Error, "GitHub answered #{@response.code} to #{@request_line}" unless success?
      end

      def found?
        return false if @response.code == "404"

        json
        true
      end

      def file_text
        return unless found?

        FileContent.new(json).text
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
