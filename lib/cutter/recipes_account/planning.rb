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
        repository = @setup.repository
        there = survey.about(repository)
        firsts = Firsts.new(@reach.clones(repository, @kind), survey.project, there&.fetch("default_branch"))
        # Each finds on GitHub what the ones before it made.
        [(made.shelf unless there), (made.guard(rules) unless @setup.environment.empty?), made.right,
         *made.recipes(firsts, survey.newest)].compact
      end
    end
  end
end
