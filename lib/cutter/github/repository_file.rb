# frozen_string_literal: true

require "uri"
require_relative "raw_text"
require_relative "repository_path"

module Cutter
  module GitHub
    class RepositoryFile
      def initialize(connection, repository, path)
        @connection = connection
        @path = "#{repository}/contents/#{RepositoryPath.new(path)}"
      end

      def bytes(commit) = @connection.raw("#{@path}?#{URI.encode_www_form(ref: commit)}").file_bytes

      def text(commit) = bytes(commit)&.then { RawText.new(it).to_s }
    end
  end
end
