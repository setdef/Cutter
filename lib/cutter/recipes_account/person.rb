# frozen_string_literal: true

require_relative "../command_line/prompt"
require_relative "../command_line/refusal"
require_relative "../command_line/relayed"
require_relative "allowing"

module Cutter
  module RecipesAccount
    class Person
      ASKED = "Do all of this on GitHub? [y/N] "
      NO = "nothing changed, since you didn't answer y"
      LOGIN = "gh has no login for github.com; run gh auth login, then run this again"

      def initialize(console, hub)
        @prompt = CommandLine::Prompt.new(console)
        @gh = hub
      end

      def agree(owner)
        @prompt.check("your yes")
        raise CommandLine::Refusal, LOGIN unless @gh.run(%w[auth status --hostname github.com]).done?

        CommandLine::Relayed.refusing { keyed(owner) }
        raise CommandLine::Refusal, NO unless @prompt.line(ASKED).strip.match?(/\Ay(?:es)?\z/i)
      end

      private

      def keyed(owner)
        # GitHub tells an organization's owners alone, and says nothing of a
        # person's account, which allows deploy keys.
        found = @gh.api("GET", "orgs/#{owner}").found
        return unless found && found["deploy_keys_enabled_for_repositories"] == false

        raise CommandLine::Refusal, "#{owner} doesn't allow deploy keys, so nothing changed; #{Allowing.at(owner)}"
      end
    end
  end
end
