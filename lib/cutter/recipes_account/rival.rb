# frozen_string_literal: true

require_relative "held_recipes"
require_relative "homebrew"
require_relative "scoop"

module Cutter
  module RecipesAccount
    class Rival
      # The other package manager whose recipes a repository may hold.
      OF = { HOMEBREW.job => SCOOP, SCOOP.job => HOMEBREW }.freeze

      def initialize(kind, reach, setup)
        @kind = OF.fetch(kind.job)
        @reach = reach
        @setup = setup
      end

      # @dynamic kind
      attr_reader :kind

      def shares? = usual? || named? || holds?

      private

      def repository = @setup.repository

      def usual? = repository.casecmp?("#{@setup.owner}/#{kind.repository}")

      def named?
        @reach.survey.jobs(kind.workflow).any? do |job|
          given = job.given("with", kind.place)
          # What only a run works out may be this repository.
          given.include?("${{") || given.casecmp?(repository)
        end
      end

      def holds? = HeldRecipes.new(@reach, repository, kind).any?
    end
  end
end
