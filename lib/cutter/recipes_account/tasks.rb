# frozen_string_literal: true

require_relative "deploy_keys"
require_relative "guard"
require_relative "right"
require_relative "secret"
require_relative "task"
require_relative "writing"

module Cutter
  module RecipesAccount
    class Tasks
      def initialize(hub, setup)
        @gh = hub
        @setup = setup
      end

      def shelf
        repository = @setup.repository
        words = ["--public", "--add-readme", "--description", "What #{@setup.channel} installs"]
        Task.new(repository, "make the public repository", "it is there") do
          @gh.run(["repo", "create", repository, *words]).check
        end
      end

      def guard(rules)
        name = @setup.environment
        shown = rules.map { it.fetch(:name) }.join(", ")
        Task.new("environment #{name}", "make it for runs of #{shown} alone, unless it is there", "it is there") do
          Guard.new(@gh, @setup.project, name).set(rules)
        end
      end

      def right
        repository = @setup.repository
        Task.new(@setup.secret, "make a deploy key that may write to #{repository}, and keep it as this secret, " \
                                "unless both are there", "it holds a key that may write to #{repository}") do
          Right.new(DeployKeys.new(@gh, repository), Secret.of(@gh, @setup), @setup.title).grant
        end
      end

      def recipes(firsts, releases)
        writings = releases.flat_map { |release| firsts.of(release).map { Writing.new(it, release.version) } }
        writings.map { it.task(@gh, @setup.repository) }
      end
    end
  end
end
