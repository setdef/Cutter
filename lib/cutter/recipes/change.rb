# frozen_string_literal: true

require_relative "fitting"
require_relative "installed"
require_relative "newcomers"

module Cutter
  module Recipes
    class Change
      def initialize(shelf, release)
        @shelf = shelf
        @release = release
        @there = Installed.new(shelf, release)
        @newcomers = Newcomers.new(shelf, release)
      end

      def found = @there.found

      def recipes
        @recipes ||= found.empty? ? @newcomers.to_a : @there.behind.map { it.at(@release) }
      end

      def needed? = !recipes.empty?

      def kept_out = (@newcomers.kept_out if found.empty?)

      def faults
        there = found.group_by(&:path)
        recipes.flat_map { |recipe| Fitting.new(@shelf, recipe, there.fetch(recipe.path, [])).faults }
      end

      def commit(checkout)
        checkout.stage
        checkout.commit(recipes.map { "#{it.name} #{@release.version}" }.join(", "))
      end
    end
  end
end
