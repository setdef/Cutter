# frozen_string_literal: true

module Cutter
  module RecipesAccount
    class Plan
      # What comes next, by whether everything is set up.
      NEXTS = { true => "Commit the job, and push it. Your next release goes to %<channel>s, and nobody does " \
                        "anything for one.",
                false => "Put right what stopped it, then run this again. It does only what is missing." }.freeze

      def initialize(workflow, setup, tasks, person)
        @workflow = workflow
        @setup = setup
        @tasks = tasks
        @person = person
      end

      # @dynamic tasks
      attr_reader :tasks

      def project = "#{@setup.project} and its workflow #{@workflow}"

      def notes = @setup.notes

      def open = @person.agree(@setup.owner)

      def close
        # The key's files are gone by then, and gh keeps its login.
      end

      def nexts(whole) = [format(NEXTS.fetch(whole), channel: @setup.channel)]
    end
  end
end
