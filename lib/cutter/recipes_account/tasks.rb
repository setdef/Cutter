# frozen_string_literal: true

require_relative "task"

module Cutter
  module RecipesAccount
    class Tasks
      def initialize(hub, setup)
        @gh = hub
        @setup = setup
      end

      def all(shelved)
        # Each finds on GitHub what the ones before it made.
        [(shelf unless shelved.there?), *recipes(shelved.firsts)].compact
      end

      private

      def shelf
        repository = @setup.repository
        words = ["--public", "--add-readme", "--description", "What #{@setup.channel} installs"]
        Task.new(repository, "make the public repository", "it is there") do
          @gh.run(["repo", "create", repository, *words]).check
        end
      end

      def recipes(firsts) = firsts.flat_map(&:writings).map { it.task(@gh, @setup.repository) }
    end
  end
end
