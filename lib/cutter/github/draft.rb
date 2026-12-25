# frozen_string_literal: true

require "English"
require "tmpdir"
require "uri"
require_relative "error"

module Cutter
  module GitHub
    class Draft
      def initialize(connection, repository, release)
        @connection = connection
        @path = "#{repository}/releases/#{release.fetch('id')}"
        @tag = release.fetch("tag_name")
        @upload_url = release.fetch("upload_url").sub(/\{.*\}\z/, "")
      end

      def self.write(folder, name, content)
        path = File.join(folder, name)
        File.binwrite(path, content)
        [name, path]
      end

      def release(files, latest, &)
        upload(files, &)
        publish(latest)
      end

      private

      def upload(files)
        upload_contents(yield(upload_files(files)))
      rescue Error
        raise Error, "#{$ERROR_INFO}; #{discarded}"
      end

      def publish(latest)
        # Unless it is told otherwise, GitHub makes the release it publishes
        # the latest, whatever its version. It takes the answer as text.
        @connection.request("PATCH", @path, body: { draft: false, make_latest: latest.to_s }).json
      rescue Unanswered
        # The release may be published, and deleting a published release
        # would undo what this run set out to do.
        raise Error, "#{$ERROR_INFO}; the release #{@tag} may be published"
      rescue Error
        raise Error, "#{$ERROR_INFO}; #{discarded}"
      end

      def discarded
        @connection.request("DELETE", @path).check
        "the release #{@tag} was not published, and its draft is deleted"
      rescue Error
        "the release #{@tag} was not published, and its draft could not be deleted; the next run deletes it"
      end

      def upload_files(files) = files.to_h { |name, path| [upload_file(name, path), path] }

      def upload_contents(contents) = Dir.mktmpdir { |folder| upload_written(folder, contents) }

      def upload_written(folder, contents)
        upload_files(contents.to_h { |name, content| Draft.write(folder, name, content) })
      end

      def upload_file(name, path)
        # GitHub may store a file under another name than the one it was
        # sent under, and says which in its answer. It renames a name with
        # special characters or a leading or trailing period.
        @connection.upload("#{@upload_url}?#{URI.encode_www_form(name:)}", path).json.fetch("name")
      end
    end
  end
end
