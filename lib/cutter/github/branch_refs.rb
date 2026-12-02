# frozen_string_literal: true

require_relative "repository_path"

module Cutter
  module GitHub
    class BranchRefs
      HEADS = "refs/heads/"

      def initialize(connection, repository)
        @connection = connection
        @path = "#{repository}/git"
      end

      def starting(prefix)
        refs = @connection.request("GET", "#{@path}/matching-refs/heads/#{prefix}?per_page=100")
        refs.pages(@connection).flatten.map { it.fetch("ref").delete_prefix(HEADS) }
      end

      def create(branch, commit)
        @connection.request("POST", "#{@path}/refs", body: { ref: "#{HEADS}#{branch}", sha: commit }).check
      end

      def delete(branch) = @connection.request("DELETE", "#{@path}/#{HEADS}#{RepositoryPath.new(branch)}").check
    end
  end
end
