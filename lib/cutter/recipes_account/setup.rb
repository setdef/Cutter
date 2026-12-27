# frozen_string_literal: true

module Cutter
  module RecipesAccount
    # What to set up: the project's and the recipes' repositories, the
    # environment that keeps the secret, if any, the secret's name, and why
    # a release gets no first recipe.
    Setup = Data.define(:channel, :project, :repository, :environment, :secret, :unwritten)

    class Setup
      # @dynamic channel, project, repository, environment, secret, unwritten

      def owner = repository.split("/").fetch(0)

      def title = "Cutter, for the releases of #{project}"

      def notes
        unwritten + reach + (environment.empty? ? open_to_all : []) + consent
      end

      private

      def reach
        ["The key can change every file of #{repository}, and reaches no other repository. It doesn't end. To take it",
         "back, delete it at https://github.com/#{repository}/settings/keys."]
      end

      def open_to_all
        ["The job names no environment, so a workflow on any branch of #{project} can read the key. With",
         "environment: #{channel.job} under with:, only runs of your trunk, release branches, and version tags can."]
      end

      def consent = ["cutter does this as you, through gh, GitHub's command line, and never sees your login."]
    end
  end
end
