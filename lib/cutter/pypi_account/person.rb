# frozen_string_literal: true

require_relative "../command_line/prompt"

module Cutter
  module PyPIAccount
    class Person
      def initialize(console)
        @prompt = CommandLine::Prompt.new(console)
        @err = console.err
      end

      def check = @prompt.check("your word once PyPI has each project's publisher")

      def did?(steps, sought)
        @err.puts("", *steps)
        @prompt.line("Press Enter once PyPI lists #{sought}, or type no: ").strip.empty?
      end
    end
  end
end
