# frozen_string_literal: true

require_relative "guide"
require_relative "manual"
require_relative "option_table"
require_relative "takes"
require_relative "topic"
require_relative "usage_error"

module Cutter
  module CommandLine
    class Help
      ABOUT = <<~TEXT
        cutter help shows cutter's help, or the help of COMMAND, on standard
        output.
      TEXT

      # The help of cutter is text, so it takes no option that chooses the
      # format of a document.
      EXAMPLES = {
        "cutter help" => "Show the help of cutter",
        "cutter help lint" => "Show the help of lint"
      }.freeze

      TOPIC = Topic.new("help [COMMAND]", Guide.new("Show this help, or the help of COMMAND", ABOUT, EXAMPLES),
                        Takes.new([], %w[text], OptionTable::GLOBAL - OptionTable::DOCUMENT))

      def initialize(console, commands)
        @console = console
        @topics = [*commands, TOPIC]
        @manual = Manual.new(@topics)
      end

      def names = @topics.map(&:name)

      def show(name)
        topic = @topics.find { it.name == name }
        @console.out.print(topic ? topic.page(@manual) : @manual.full)
        0
      end

      def brief
        @console.err.print(@manual.concise)
        2
      end

      def answer(operands, options)
        TOPIC.taking(options)
        raise UsageError, "help takes one command at most" if operands.size > 1

        operands.each { raise unknown(it) unless names.include?(it) }
        show(operands.first)
      end

      def unknown(name) = UsageError.unknown(name, "command", names)
    end
  end
end
