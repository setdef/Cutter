# frozen_string_literal: true

require "uri"
require_relative "branch_ref"
require_relative "connection"
require_relative "repository_path"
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

      def ancestor?(commit, descendant)
        # GitHub compares `base...head` as `git log base..head` would, and
        # says `ahead` when `head` has commits `base` lacks and lacks none of
        # its.
        comparison(commit, descendant) == "ahead"
      end

      def branch(name) = BranchRef.new(connection, repository, name)

      def on_branch?(commit, branch) = contains?(branch, commit)

      def contains?(head, commit)
        # GitHub answers 404 for a branch or a commit the repository doesn't
        # have, such as a release branch nobody cut.
        compared = get("compare/#{commit}...#{RepositoryPath.new(head)}?per_page=1").found_json
        %w[ahead identical].include?(compared&.fetch("status"))
      end

      def file(path, commit)
        query = URI.encode_www_form(ref: commit)
        @connection.raw("#{@repository}/contents/#{RepositoryPath.new(path)}?#{query}").file_text
      end

      def tree(commit) = TreeListing.new(@connection, @repository).paths(commit)

      private

      # @dynamic connection, repository
      attr_reader :connection, :repository

      def get(path) = @connection.request("GET", "#{@repository}/#{path}")

      def call(method, path, **body) = @connection.request(method, "#{@repository}/#{path}", body:).json

      def comparison(base, head)
        # One commit of the comparison is enough to read its status, and
        # fewer make a shorter answer.
        get("compare/#{base}...#{head}?per_page=1").json.fetch("status")
      end
    end
  end
end
