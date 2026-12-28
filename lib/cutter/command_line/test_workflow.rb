# frozen_string_literal: true

require_relative "printable"
require_relative "refusal"
require_relative "workflow_calls"
require_relative "workflow_question"

module Cutter
  module CommandLine
    class TestWorkflow
      def initialize(root, trunk, console, answers)
        @root = root
        @trunk = trunk
        @console = console
        @answers = answers
      end

      def file = given || sole(running)

      private

      def given
        name = @answers.workflow or return
        path = name.include?("/") ? name : "#{WorkflowCalls::FOLDER}/#{name}"
        workflows.find { it.name == path } || raise(Refusal, "no workflow at #{Printable.name(path)}")
      end

      def workflows = @workflows ||= WorkflowCalls.of(@root, "init")

      def running
        # One that has a job of Cutter's already is the one.
        found = workflows.select { it.tests?(@trunk) }
        ours = found.select(&:cutters?)
        ours.empty? ? found : ours
      end

      def sole(found)
        return found.first if found.size <= 1

        question = WorkflowQuestion.new(found, @trunk)
        raise Refusal, question.unasked if @answers.no_input? || !@console.input.tty?

        question.ask(@console)
      end
    end
  end
end
