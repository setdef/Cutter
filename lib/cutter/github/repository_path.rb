# frozen_string_literal: true

require "uri"
require_relative "response"

module Cutter
  module GitHub
    class RepositoryPath
      def initialize(path)
        @segments = path.split("/", -1)
        # A URL resolves `.` and `..`, which would take the request out of the
        # repository's contents to another part of GitHub's API.
        return unless @segments.any? { %w[. ..].include?(it) || it.empty? }

        raise Error, "#{path} is no path of a file in the repository"
      end

      def to_s = @segments.map { URI.encode_uri_component(it) }.join("/")
    end
  end
end
