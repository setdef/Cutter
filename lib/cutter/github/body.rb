# frozen_string_literal: true

require "json"
require_relative "raw_text"

module Cutter
  module GitHub
    class Body
      RAW = "application/vnd.github.raw"

      def initialize(response)
        @response = response
        # Net::HTTP gives nil for the body of a status that has none, such as 204.
        @bytes = response.body.to_s
      end

      def json = JSON.parse(@bytes)

      def file_text
        # GitHub answers a request for a file's raw content with the file's
        # bytes, and a folder, a symbolic link to no file, or a submodule with
        # JSON.
        RawText.new(@bytes).to_s if @response.content_type.to_s.start_with?(RAW)
      end
    end
  end
end
