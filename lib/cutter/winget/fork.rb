# frozen_string_literal: true

require_relative "../github/error"
require_relative "community"
require_relative "shelf"

module Cutter
  module WinGet
    class Fork
      # @dynamic account
      attr_reader :account

      def initialize(connection, account)
        @connection = connection
        @account = account
        @name = "#{account}/#{File.basename(Community::REPOSITORY)}"
        @path = "repos/#{@name}/git"
      end

      def texts(request, branch) = Shelf.new(@connection, @name, branch).texts(request.paths)

      def offer(branch, files, message)
        # A request adds one folder, so it needs no newer commit than the fork
        # has, and a branch made anew from there never holds a second version.
        # GitHub asks for a right to change workflow files to bring a fork up
        # to date.
        parent = tip(Community::TRUNK) || raise(GitHub::Error, "there is no repository #{@name} on GitHub")
        point(branch, post("commits", message:, tree: grown(parent, files), parents: [parent]))
      end

      private

      def tip(branch) = get("ref/heads/#{branch}").found_json&.dig("object", "sha")

      def grown(commit, files)
        entries = files.map { |path, content| { path:, content:, mode: "100644", type: "blob" } }
        post("trees", base_tree: get("commits/#{commit}").json.dig("tree", "sha"), tree: entries)
      end

      def point(branch, sha)
        return move(branch, sha) if tip(branch)

        @connection.request("POST", "#{@path}/refs", body: { ref: "refs/heads/#{branch}", sha: }).check
      end

      def move(branch, sha)
        @connection.request("PATCH", "#{@path}/refs/heads/#{branch}", body: { sha:, force: true }).check
      end

      def get(target) = @connection.request("GET", "#{@path}/#{target}")

      def post(kind, **body) = @connection.request("POST", "#{@path}/#{kind}", body:).json.fetch("sha")
    end
  end
end
