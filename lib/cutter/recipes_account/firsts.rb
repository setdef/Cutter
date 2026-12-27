# frozen_string_literal: true

require_relative "../recipes/change"

module Cutter
  module RecipesAccount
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
          change.found.empty? ? change.recipes : []
        end
      end
    end
  end
end
