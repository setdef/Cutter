# frozen_string_literal: true

require_relative "../github/connection"
require_relative "../recipes_account/gh"
require_relative "../recipes_account/rules"
require_relative "../recipes_account/survey"
require_relative "account"
require_relative "given"
require_relative "person"
require_relative "plan"
require_relative "tasks"

module Cutter
  module WinGetAccount
    class Planning
      def initialize(project, github, program)
        @project = project
        log = project.console.err
        @given = Given.new(->(token) { GitHub::Connection.new(github, token, log) })
        @hub = RecipesAccount::Gh.new(log, program:)
      end

      def plan(wanted)
        setup = wanted.setup(RecipesAccount::Survey.new(@given.connection, @project).name)
        account = Account.new(setup.account, @given)
        tasks = Tasks.new(@hub, setup, @given).to_a(rules, account)
        Plan.new(setup, tasks, Person.new(@project.console, @hub, account), @given)
      end

      private

      def rules = RecipesAccount::Rules.new(@project.packages).to_a
    end
  end
end
