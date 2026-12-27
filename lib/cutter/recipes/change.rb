# frozen_string_literal: true

require_relative "fitting"
require_relative "newcomers"

module Cutter
  module Recipes
    class Change
      def initialize(shelf, release)
        @shelf = shelf
        @release = release
        # The project's recipes that are there.
        @found = shelf.recipes.select { it.standing(release).any? }
      end

      # @dynamic found
      attr_reader :found

      def recipes = @recipes ||= found.empty? ? Newcomers.new(@shelf, @release).to_a : behind.map { it.at(@release) }

      def needed? = !recipes.empty?

      def faults
        there = found.group_by(&:path)
        recipes.flat_map { |recipe| Fitting.new(@shelf, recipe, there.fetch(recipe.path, [])).faults }
      end

      def commit(checkout)
        checkout.stage
        checkout.commit(recipes.map { "#{it.name} #{@release.version}" }.join(", "))
      end

      private

      def behind
        @shelf.following(found, @release).select { it.standing(@release).behind?(@release.version) }
      end
    end
  end
end
