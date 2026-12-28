# frozen_string_literal: true

require_relative "../command_line/relayed"
require_relative "../command_line/repository_name"
require_relative "selection"
require_relative "shell"
require_relative "visit"
require_relative "workflow"

module Cutter
  module NpmAccount
    class Channel
      # Cutter's workflow that publishes to npm. npm compares the one that
      # calls it.
      CALLED = "npm.yml"

      def initialize(github: "https://api.github.com", npm: "https://registry.npmjs.org", shell: Shell)
        @github = github
        @npm = npm
        @shell = shell
      end

      def plan(words, project)
        chosen = Selection.new(words, project).chosen
        job = project.job(CALLED)
        visit = Visit.new(@npm, project.console, @shell)
        CommandLine::Relayed.refusing { visit.plan(chosen, workflow(project, job)) }
      end

      private

      def workflow(project, job) = Workflow.new(CommandLine::RepositoryName.new(@github, project, "npm").to_s, job)
    end
  end
end
