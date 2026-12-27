# frozen_string_literal: true

require_relative "../github/error"
require_relative "../github/new_commit"
require_relative "community"
require_relative "shelf"

module Cutter
  module WinGet
    class Fork
      def initialize(connection, account)
        @connection = connection
        @account = account
        @name = "#{account}/#{File.basename(Community::REPOSITORY)}"
        @path = "repos/#{@name}/git"
      end

      def head(branch) = "#{@account}:#{branch}"

      def texts(request, branch) = Shelf.new(@connection, @name, branch).texts(request.paths)

      def offer(branch, files, message)
        # A request adds one folder, so it needs no newer commit than the fork
        # has, and a branch made anew from there never holds a second version.
        # GitHub asks for a right to change workflow files to bring a fork up
        # to date.
        parent = tip(Community::TRUNK) || raise(GitHub::Error, "there is no repository #{@name} on GitHub")
        commit = GitHub::NewCommit.new(@connection, "repos/#{@name}", parent)
        point(branch, commit.create(message, files.transform_values { ["100644", it] }))
      end

      private

      def tip(branch) = get("ref/heads/#{branch}").found_json&.dig("object", "sha")

      def point(branch, sha)
        return move(branch, sha) if tip(branch)

        @connection.request("POST", "#{@path}/refs", body: { ref: "refs/heads/#{branch}", sha: }).check
      end

      def move(branch, sha)
        @connection.request("PATCH", "#{@path}/refs/heads/#{branch}", body: { sha:, force: true }).check
      end

      def get(target) = @connection.request("GET", "#{@path}/#{target}")
    end
  end
end
