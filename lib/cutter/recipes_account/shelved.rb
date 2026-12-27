# frozen_string_literal: true

require_relative "firsts"

module Cutter
  module RecipesAccount
    class Shelved
      def initialize(reach, kind, repository)
        @reach = reach
        @kind = kind
        @repository = repository
      end

      def there? = !about.empty?

      def firsts = @firsts ||= survey.newest.map { finder.of(it) }

      private

      def survey = @reach.survey

      def about = @about ||= survey.about(@repository) || {}

      def finder
        shelves = @reach.clones(@repository, @kind)
        Firsts.new(shelves, survey.project, about["default_branch"])
      end
    end
  end
end
