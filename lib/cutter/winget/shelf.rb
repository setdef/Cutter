# frozen_string_literal: true

require "uri"
require_relative "../github/repository_file"

module Cutter
  module WinGet
    class Shelf
      def initialize(connection, repository, branch)
        @connection = connection
        @repository = "repos/#{repository}"
        @branch = branch
      end

      def list(folder) = @connection.request("GET", "#{@repository}/contents/#{folder}?#{query}").found_json || []

      def texts(paths)
        paths.to_h { [File.basename(it), GitHub::RepositoryFile.new(@connection, @repository, it).text(@branch).to_s] }
      end

      private

      def query = URI.encode_www_form(ref: @branch)
    end
  end
end
