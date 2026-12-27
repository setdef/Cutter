# frozen_string_literal: true

require_relative "../recipes/installed"

module Cutter
  module RecipesAccount
    class HeldRecipes
      def initialize(reach, repository, kind)
        @reach = reach
        @repository = repository
        @kind = kind
      end

      def any?
        survey = @reach.survey
        releases = survey.newest
        branch = survey.about(@repository)&.fetch("default_branch")
        @reach.clones(@repository, @kind).with(branch, survey.project) { installed?(it, releases) }
      end

      private

      def installed?(shelf, releases) = releases.any? { !Recipes::Installed.new(shelf, it).found.empty? }
    end
  end
end
