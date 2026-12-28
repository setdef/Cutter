# frozen_string_literal: true

module Cutter
  module RecipesAccount
    class Owner
      # The owner of a repository, as GitHub tells of it.
      PAGE = "https://github.com/settings/installations"

      def initialize(given)
        @given = given
      end

      def installations
        # The page on which the owner's GitHub Apps are installed.
        return PAGE unless @given["type"] == "Organization"

        "https://github.com/organizations/#{@given['login']}/settings/installations"
      end
    end
  end
end
