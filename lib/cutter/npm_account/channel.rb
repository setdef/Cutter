# frozen_string_literal: true

require_relative "../command_line/refusal"
require_relative "../command_line/relayed"
require_relative "../command_line/repository_name"
require_relative "../npm/manifest"
require_relative "../recipes_account/gate"
require_relative "home"
require_relative "shell"
require_relative "visit"
require_relative "workflow"

module Cutter
  module NpmAccount
    class Channel
      # Cutter's workflow that publishes to npm. npm compares the one that
      # calls it.
      CALLED = "npm.yml"

      def self.check(words)
        stranger = words.find { !Npm::Manifest::NAME.match?(it) }
        raise CommandLine::Refusal, "#{stranger.inspect} is no name of an npm package" if stranger
      end

      def initialize(github: "https://api.github.com", npm: "https://registry.npmjs.org", shell: Shell, program: "gh")
        @github = github
        @npm = npm
        @shell = shell
        @program = program
      end

      def plan(words, project)
        Channel.check(words)
        job = project.job(CALLED)
        gate = opened(project, job)
        CommandLine::Relayed.refusing do
          Visit.new(project, shell(project), gate).plan(words, workflow(project, job, gate))
        end
      end

      private

      def opened(project, job) = RecipesAccount::Gate.new(project, job, "npm", program: @program).tap(&:open)

      def shell(project) = @shell.new(@npm, Home.new, project.console.err)

      def workflow(project, job, gate)
        Workflow.new(CommandLine::RepositoryName.new(gate.reading(@github), project, "npm").to_s, job)
      end
    end
  end
end
