# frozen_string_literal: true

require_relative "../prose"
require_relative "printable"
require_relative "refusal"

module Cutter
  module CommandLine
    class WorkflowQuestion
      # What a person passes in place of an answer at the terminal.
      ANSWER = "pass --workflow FILE"

      def initialize(found, trunk)
        @found = found
        @names = found.map { Printable.name(it.name) }
        @trunk = trunk
      end

      def unasked = "#{Prose.list(@names)} run on pushes to #{@trunk}; #{ANSWER} for the one with your tests"

      def ask(console)
        console.err.print("Which workflow runs your tests?\n#{listed}")
        @found.fetch(number(console) - 1)
      end

      private

      def listed = @names.each_with_index.map { |name, at| "  #{at + 1}  #{name}\n" }.join

      def number(console)
        # Asks again for anything but one of the numbers.
        numbers = [*1..@names.size]
        console.err.print("Answer #{numbers.join(' or ')}: ")
        given = Integer(typed(console).strip, 10, exception: false)
        numbers.include?(given) ? given.to_i : number(console)
      end

      def typed(console) = console.input.gets || raise(Refusal, "it got no answer; #{ANSWER}")
    end
  end
end
