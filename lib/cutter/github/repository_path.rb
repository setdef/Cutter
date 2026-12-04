# frozen_string_literal: true

require "uri"
require_relative "../file_path"
require_relative "response"

module Cutter
  module GitHub
    class RepositoryPath
      def initialize(path)
        @segments = FilePath.parts(path)
        # A URL resolves `.` and `..`, which would take the request out of the
        # repository's contents to another part of GitHub's API.
        raise Error, "#{path} is no path of a file in the repository" unless FilePath.file?(path)
      end

      def to_s = @segments.map { URI.encode_uri_component(it) }.join("/")
    end
  end
end
