# frozen_string_literal: true

require "uri"
require_relative "branch_ref"
require_relative "connection"
require_relative "repository_file"
require_relative "tags"
require_relative "tree_listing"

module Cutter
  module GitHub
    class Repository
      def initialize(connection, repository)
        @connection = connection
        @repository = "repos/#{repository}"
        @refs = Tags.new(connection, @repository)
      end

      def problem = @connection.problem

      def start_workflow(workflow, branch)
        path = "#{@repository}/actions/workflows/#{URI.encode_uri_component(workflow)}/dispatches"
        # GitHub refuses a workflow with no `workflow_dispatch` trigger, a
        # file the repository lacks, and a token without `actions: write` the
        # same way each time.
        @connection.request("POST", path, body: { ref: branch }).rejecting.check
      end

      def annotated_tag?(tag) = @refs.annotated?(tag)

      def tag_commit(tag) = @refs.commit(tag)

      def tags
        pages = get("tags?per_page=100").pages(@connection)
        pages.flatten.to_h { |tag| [tag.fetch("name"), tag.fetch("commit").fetch("sha")] }
      end

      def branch(name) = BranchRef.new(connection, repository, name)

      def file(path, commit) = content(path).text(commit)

      def bytes(path, commit) = content(path).bytes(commit)

      def tree(commit) = TreeListing.new(@connection, @repository).paths(commit)

      private

      # @dynamic connection, repository
      attr_reader :connection, :repository

      def content(path) = RepositoryFile.new(@connection, @repository, path)

      def get(path) = @connection.request("GET", "#{@repository}/#{path}")

      def call(method, path, **body) = @connection.request(method, "#{@repository}/#{path}", body:).json
    end
  end
end
