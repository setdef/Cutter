# frozen_string_literal: true

module Cutter
  module Recipes
    class Fitting
      def initialize(shelf, recipe, replaced)
        @shelf = shelf
        @recipe = recipe
        @replaced = replaced
      end

      def faults = found.map { "#{@recipe.path}: #{it}" }

      def found
        put
        return [] if @shelf.sound?(@recipe)

        # A fault that the recipe there has too keeps nobody from the release,
        # whether it was there before or the check has a new rule.
        @shelf.faults(@recipe) - faults_before
      ensure
        put
      end

      private

      def put = @recipe.put_in(@shelf.checkout)

      def faults_before
        @replaced.flat_map do |recipe|
          recipe.put_in(@shelf.checkout)
          @shelf.faults(recipe)
        end
      end
    end
  end
end
