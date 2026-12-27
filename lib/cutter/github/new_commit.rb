# frozen_string_literal: true

module Cutter
  module GitHub
    class NewCommit
      def initialize(connection, repository, parent)
        @connection = connection
        @path = "#{repository}/git"
        @parent = parent
      end

      def create(message, files)
        # With no author given, GitHub takes the token's account for it and
        # signs the commit.
        tree = post("trees", base_tree: @parent, tree: files.map { |path, (mode, bytes)| entry(path, mode, bytes) })
        post("commits", message:, tree:, parents: [@parent])
      end

      private

      def entry(path, mode, bytes) = { path:, mode:, type: "blob", **contents(bytes) }

      def contents(bytes)
        # JSON holds no other bytes, and a request for each file would soon
        # meet GitHub's limit on requests that make something.
        text = bytes.dup.force_encoding(Encoding::UTF_8)
        return { content: text } if text.valid_encoding?

        { sha: post("blobs", content: [bytes].pack("m0"), encoding: "base64") }
      end

      def post(path, **body) = @connection.request("POST", "#{@path}/#{path}", body:).json.fetch("sha")
    end
  end
end
