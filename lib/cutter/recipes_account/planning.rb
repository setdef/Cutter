# frozen_string_literal: true

require_relative "firsts"
require_relative "plan"
require_relative "tasks"

module Cutter
  module RecipesAccount
    class Planning
      def initialize(reach, kind, wanted)
        @reach = reach
        @kind = kind
        @workflow = wanted.workflow
        @setup = wanted.setup(survey.name)
      end

      def plan(rules) = Plan.new(@workflow, @setup, tasks(Tasks.new(@reach.hub, @setup), rules), @reach.person)

      private

      def survey = @reach.survey

      def tasks(made, rules)
        there = survey.about(@setup.repository)
        # Each finds on GitHub what the ones before it made.
        [(made.shelf unless there), (made.guard(rules) unless @setup.environment.empty?), made.right,
         *made.recipes(firsts(there), survey.newest)].compact
      end

      def firsts(there)
        shelves = @reach.clones(@setup.repository, @kind)
        Firsts.new(shelves, survey.project, there&.fetch("default_branch"))
      end
    end
  end
end
