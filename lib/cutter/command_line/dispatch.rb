# frozen_string_literal: true

require_relative "flags"
require_relative "help"
require_relative "words"

module Cutter
  module CommandLine
    class Dispatch
      # A checkout of Cutter is no release of it.
      VERSION = "unreleased"

      # The commit of Cutter a release was built from. A checkout has none.
      COMMIT = nil

      def initialize(console, commands)
        @console = console
        @commands = commands
        @flags = Flags.new
        @help = Help.new(console, commands.values)
      end

      def answer(words)
        said = Words.new(words)
        return @help.show(said.first_of(@help.names)) if said.help?

        operands, options = @flags.parse(words)
        parsed(operands, options)
      end

      private

      def parsed(operands, options)
        name, *rest = operands
        return @help.show(name) if options.help?
        return version if options.version?

        name ? command(name, rest, options) : @help.brief
      end

      def command(name, operands, options)
        return @help.answer(operands, options) if name == Help::TOPIC.name

        command = @commands.fetch(name) { raise @help.unknown(name) }
        command.run(operands, command.taking(options), @console)
      end

      def version
        @console.out.puts("cutter #{VERSION}")
        0
      end
    end
  end
end
