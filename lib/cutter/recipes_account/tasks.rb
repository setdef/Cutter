# frozen_string_literal: true

require_relative "guard"
require_relative "key_grant"
require_relative "secret"
require_relative "task"

module Cutter
  module RecipesAccount
    class Tasks
      def initialize(hub, setup, rival)
        @gh = hub
        @setup = setup
        @rival = rival
        @guard = Guard.new(hub, setup.project, setup.environment)
      end

      def all(rules, shelved)
        # Each finds on GitHub what the ones before it made.
        [(shelf unless shelved.there?), (@guard.task(rules) unless @setup.environment.empty?), right,
         *recipes(shelved.firsts)].compact
      end

      private

      def shelf
        repository = @setup.repository
        words = ["--public", "--add-readme", "--description", "What #{@setup.channel} installs"]
        Task.new(repository, "make the public repository", "it is there") do
          @gh.run(["repo", "create", repository, *words]).check
        end
      end

      def right = KeyGrant.new(@gh, @setup, @rival).task(secret)

      def recipes(firsts) = firsts.flat_map(&:writings).map { it.task(@gh, @setup.repository) }

      def secret
        secret = Secret.of(@gh, @setup)
        @setup.environment.empty? ? secret : @guard.keeping(secret)
      end
    end
  end
end
