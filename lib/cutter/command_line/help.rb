# frozen_string_literal: true

require_relative "manual"
require_relative "topic"
require_relative "usage_error"

module Cutter
  module CommandLine
    class Help
      TOPIC = Topic.new("help [COMMAND]", "Show this help, or the help of COMMAND", <<~TEXT)
        cutter help shows cutter's help, or the help of COMMAND, on standard
        output.
      TEXT

      def initialize(console, commands, options)
        @console = console
        @topics = [*commands, TOPIC]
        @manual = Manual.new(@topics, options)
      end

      def names = @topics.map(&:name)

      def show(name)
        topic = @topics.find { it.name == name }
        @console.out.print(topic ? @manual.of(topic) : @manual.full)
        0
      end

      def brief
        @console.err.print(@manual.concise)
        2
      end

      def answer(operands)
        raise UsageError, "help takes one command at most" if operands.size > 1

        operands.each { raise unknown(it) unless names.include?(it) }
        show(operands.first)
      end

      def unknown(name) = UsageError.unknown(name, "command", names)
    end
  end
end
