# frozen_string_literal: true

module Cutter
  module RecipesAccount
    # What to set up: the project's and the recipes' repositories, the page on
    # which their owner installs a GitHub App, and why a release gets no first
    # recipe.
    Setup = Data.define(:channel, :project, :repository, :installations, :unwritten)

    class Setup
      # @dynamic channel, project, repository, installations, unwritten

      CONSENT = "cutter does this as you, through gh, GitHub's command line, and never sees your login."

      def notes = [*unwritten, CONSENT]

      def install
        "Next, install your GitHub App on #{repository}, with Contents read and write, if it isn't there: " \
          "#{installations}"
      end
    end
  end
end
