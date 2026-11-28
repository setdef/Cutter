# frozen_string_literal: true

require "tmpdir"
require "uri"

module Cutter
  module GitHub
    class Draft
      def initialize(connection, repository, release)
        @connection = connection
        @path = "#{repository}/releases/#{release.fetch('id')}"
        @upload_url = release.fetch("upload_url").sub(/\{.*\}\z/, "")
      end

      def self.write(folder, name, content)
        path = File.join(folder, name)
        File.binwrite(path, content)
        [name, path]
      end

      def upload_files(files) = files.to_h { |name, path| [upload(name, path), path] }

      def upload_contents(contents) = Dir.mktmpdir { |folder| upload_written(folder, contents) }

      def publish = @connection.request("PATCH", @path, body: { draft: false }).json

      private

      def upload_written(folder, contents)
        upload_files(contents.to_h { |name, content| Draft.write(folder, name, content) })
      end

      def upload(name, path)
        # GitHub may store a file under another name than the one it was
        # sent under, and says which in its answer.
        @connection.upload("#{@upload_url}?#{URI.encode_www_form(name:)}", path).json.fetch("name")
      end
    end
  end
end
