# frozen_string_literal: true

require_relative "plan"
require_relative "rival"
require_relative "shelved"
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

      def plan(rules)
        shelved = Shelved.new(@reach, @kind, @setup.repository)
        setup = @setup.with(unwritten: shelved.firsts.filter_map(&:note))
        tasks = Tasks.new(@reach.hub, setup, Rival.new(@kind, @reach, setup)).all(rules, shelved)
        Plan.new(@workflow, setup, tasks, @reach.person)
      end

      private

      def survey = @reach.survey
    end
  end
end
