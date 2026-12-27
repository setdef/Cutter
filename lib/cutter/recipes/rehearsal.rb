# frozen_string_literal: true

require_relative "fitting"
require_relative "newcomers"

module Cutter
  module Recipes
    class Rehearsal
      def initialize(shelf, release, place)
        @shelf = shelf
        @release = release
        @place = place
        @found = shelf.recipes.select { it.standing(release).any? }
      end

      def lines
        return newcomers if @found.empty?

        @shelf.following(@found, @release).map { said(it.at(@release), it) }
      end

      private

      def newcomers
        those = Newcomers.new(@shelf, @release)
        kept_out = those.kept_out
        kept_out ? [refused([kept_out])] : those.to_a.map { first(it) }
      end

      def first(recipe)
        faults = Fitting.new(@shelf, recipe, []).faults
        faults.empty? ? "Cutter would write the first #{recipe.path} for #{@place}." : refused(faults)
      end

      def said(recipe, standing)
        faults = Fitting.new(@shelf, recipe, [standing]).faults
        return refused(faults) unless faults.empty?

        "Cutter would put the next release in #{recipe.path}, which is at #{standing.standing(@release)}, " \
          "for #{@place}."
      end

      def refused(faults) = "Cutter wouldn't publish to #{@place}: #{faults.join('; ')}."
    end
  end
end
