# frozen_string_literal: true

require_relative "plan"
require_relative "shelved"
require_relative "tasks"

module Cutter
  module RecipesAccount
    class Planning
      def initialize(reach, kind, wanted)
        @reach = reach
        @kind = kind
        @workflow = wanted.workflow
        @setup = wanted.setup(reach.survey)
      end

      def plan
        shelved = Shelved.new(@reach, @kind, @setup.repository)
        setup = @setup.with(unwritten: shelved.firsts.filter_map(&:note))
        Plan.new(@workflow, setup, Tasks.new(@reach.hub, setup).all(shelved), @reach.person)
      end
    end
  end
end
