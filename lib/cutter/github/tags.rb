# frozen_string_literal: true

module Cutter
  module GitHub
    class Tags
      def initialize(connection, repository)
        @connection = connection
        @repository = repository
      end

      def annotated?(name) = ref(name).dig("object", "type") == "tag"

      def commit(name) = commit_of(ref(name).fetch("object"))

      private

      def ref(name) = get("git/ref/tags/#{name}").json

      def commit_of(object)
        # A tag object names another object, which may be a tag object too.
        sha = object.fetch("sha")
        object.fetch("type") == "tag" ? commit_of(get("git/tags/#{sha}").json.fetch("object")) : sha
      end

      def get(path) = @connection.request("GET", "#{@repository}/#{path}")
    end
  end
end
