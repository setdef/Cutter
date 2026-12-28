# frozen_string_literal: true

require_relative "../command_line/closing"

module Cutter
  module RecipesAccount
    class Plan
      DONE = "Then commit the job, and push it. Your next release goes to %<channel>s, and nobody does anything for " \
             "one."
      AGAIN = "Put right what stopped it, then run this again. It does only what is missing."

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

      def open = @person.agree

      def close
        # gh keeps its login, and cutter never had one.
      end

      def closing
        CommandLine::Closing.new([@setup.install, format(DONE, channel: @setup.channel)], [AGAIN])
      end
    end
  end
end
