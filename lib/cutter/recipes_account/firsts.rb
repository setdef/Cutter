# frozen_string_literal: true

require_relative "../recipes/change"
require_relative "writing"

module Cutter
  module RecipesAccount
    First = Data.define(:release, :recipes, :kept_out)

    class First
      # @dynamic release, recipes, kept_out

      def note = kept_out && "For #{release.tag}, #{kept_out}."

      def writings = recipes.map { Writing.new(it, release.version) }
    end

    class Firsts
      def initialize(shelves, project, branch)
        @shelves = shelves
        @project = project
        @branch = branch
      end

      def of(release)
        @shelves.with(@branch, @project) do |shelf|
          change = Recipes::Change.new(shelf, release)
          # The job puts a release in a recipe that is there, once the package
          # manager's check has passed it.
          First.new(release, change.found.empty? ? change.recipes : [], change.kept_out)
        end
      end
    end
  end
end
