# frozen_string_literal: true

require "uri"

module Cutter
  module WinGet
    class Shelf
      def initialize(connection, repository, branch)
        @connection = connection
        @path = "repos/#{repository}/contents"
        @query = URI.encode_www_form(ref: branch)
      end

      def list(folder) = @connection.request("GET", "#{@path}/#{folder}?#{@query}").found_json || []

      def texts(paths)
        paths.to_h { [File.basename(it), @connection.raw("#{@path}/#{it}?#{@query}").file_text.to_s] }
      end
    end
  end
end
