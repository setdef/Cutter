# frozen_string_literal: true

require_relative "connecting_jobs"
require_relative "github_remote"
require_relative "repository"

module Cutter
  module CommandLine
    class ConnectProject
      def initialize(options, console)
        @console = console
        @repository = Repository.new(options.directory, console.trace(options), "connect")
      end

      # @dynamic console
      attr_reader :console

      def root = @repository.root

      def name = GitHubRemote.new(@repository.origin).name

      def job(workflow) = ConnectingJobs.new(root, workflow).sole
    end
  end
end
