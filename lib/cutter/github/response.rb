# frozen_string_literal: true

require "json"
require "net/http"
require_relative "error"

module Cutter
  module GitHub
    class Response
      RAW = "application/vnd.github.raw"
      NEXT_PAGE = /<([^>]+)>;\s*rel="next"/

      def initialize(request_line, response)
        @request_line = request_line
        @response = response
      end

      def json
        check
        JSON.parse(@response.body)
      rescue JSON::ParserError
        # The parser's message quotes the body, and an error shows its cause
        # when something prints it whole.
        raise Error.new("GitHub's answer to #{@request_line} is not JSON", status:), cause: nil
      end

      def check
        # The body stays out of the message, since a message gets written to
        # a log that other people read.
        raise Error.new("GitHub answered #{status} to #{@request_line}", status:) unless success?
      end

      def found?
        return false if missing?

        check
        true
      end

      def found_json = (json if found?)

      def file_text
        return unless found?

        # GitHub answers a request for a file's raw content with the file's
        # bytes, and a folder, a symbolic link to no file, or a submodule with
        # JSON.
        @response.body.dup.force_encoding(Encoding::UTF_8).scrub if raw?
      end

      def pages(connection)
        following = NEXT_PAGE.match(@response["link"].to_s)&.[](1)
        [json, *(following ? connection.follow(following).pages(connection) : [])]
      end

      private

      def status = @response.code.to_i

      def success? = @response.is_a?(Net::HTTPSuccess)

      def missing? = @response.code == "404"

      def raw? = @response.content_type.to_s.start_with?(RAW)
    end
  end
end
