# frozen_string_literal: true

module Cutter
  module Recipes
    class FirstRecipes
      def initialize(recipes, versioned, noun)
        @recipes = recipes
        # An archive that only the version in its name keeps out, if any.
        @versioned = versioned
        # What the package manager calls a recipe.
        @noun = noun
      end

      # @dynamic recipes
      attr_reader :recipes

      def kept_out
        return unless @versioned && @recipes.empty?

        "the name #{@versioned} has the version before the platform; name the archive without it, or write the " \
          "first #{@noun} by hand"
      end
    end
  end
end
