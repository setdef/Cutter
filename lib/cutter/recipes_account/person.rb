# frozen_string_literal: true

require_relative "../command_line/prompt"
require_relative "../command_line/refusal"
require_relative "login"

module Cutter
  module RecipesAccount
    class Person
      ASKED = "Do all of this on GitHub? [y/N] "
      NO = "nothing changed, since you didn't answer y"

      def initialize(console, hub)
        @prompt = CommandLine::Prompt.new(console)
        @gh = hub
      end

      def agree
        @prompt.check("your yes")
        Login.check(@gh)
        raise CommandLine::Refusal, NO unless @prompt.line(ASKED).strip.match?(/\Ay(?:es)?\z/i)
      end
    end
  end
end
