# frozen_string_literal: true

require_relative "../prose"
require_relative "printable"
require_relative "refusal"
require_relative "workflow_calls"

module Cutter
  module CommandLine
    class TestWorkflow
      # The workflow that a project's tests are in, to which the jobs go.
      ANSWER = "pass --workflow FILE"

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

        names = found.map { Printable.name(it.name) }
        raise Refusal, "#{Prose.list(names)} run on pushes to #{@trunk}; #{ANSWER} for the one with your tests" if
          @answers.no_input? || !@console.input.tty?

        asked(found, names)
      end

      def asked(found, names)
        listed = names.each_with_index.map { |name, at| "  #{at + 1}  #{name}\n" }.join
        @console.err.print("Which workflow runs your tests?\n#{listed}")
        found.fetch(number(found.size) - 1)
      end

      def number(most)
        @console.err.print("Answer #{[*1..most].join(' or ')}: ")
        line = @console.input.gets or raise(Refusal, "it got no answer; #{ANSWER}")
        Integer(line.strip, 10, exception: false).then { it&.between?(1, most) ? it : number(most) }
      end
    end
  end
end
