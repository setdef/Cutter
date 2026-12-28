# frozen_string_literal: true

require_relative "connecting_jobs"
require_relative "cutter_action"
require_relative "cutter_workflow"
require_relative "github_remote"
require_relative "local_projects"
require_relative "repository"

module Cutter
  module CommandLine
    class ConnectProject
      def initialize(options, console)
        @console = console
        @folder = options.directory
        @repository = Repository.new(@folder, console.trace(options), "connect")
      end

      # @dynamic console
      attr_reader :console

      def root = @repository.root

      def path(word) = File.expand_path(word, @folder)

      def names?(word) = @repository.names?(word)

      def name = GitHubRemote.new(@repository.origin).name

      def packages = LocalProjects.new(root).to_a

      def winget = LocalProjects.new(root).winget

      def reverts?
        jobs("build-cop.yml").any? { it.given("with", "revert") == "true" }
      end

      def jobs(workflow) = ConnectingJobs.new(root, CutterWorkflow.new(workflow)).to_a

      def job(workflow) = ConnectingJobs.new(root, CutterWorkflow.new(workflow)).sole

      def step(action) = ConnectingJobs.new(root, CutterAction.new(action)).sole
    end
  end
end
