# frozen_string_literal: true

require_relative "../command_line/prompt"
require_relative "../command_line/refusal"
require_relative "../command_line/relayed"
require_relative "../recipes_account/guard"
require_relative "../recipes_account/login"
require_relative "../recipes_account/secret"

module Cutter
  module WinGetAccount
    class Person
      PAGE = "https://github.com/settings/tokens/new?description=Cutter%2C+for+WinGet&scopes=public_repo"
      STEPS = <<~TEXT.chomp

        Open a private window of your browser, so that you stay signed in as yourself elsewhere. There:
          1. Sign in to GitHub as %<account>s.
          2. Open %<page>s
          3. Choose No expiration, leave the rest as it is, and click Generate token.
          4. Copy the token.
      TEXT
      ASKED = "Paste the token here. It doesn't show: "
      KEPT = "%<secret>s holds a token already. Paste the one here to replace it, or press Enter to keep it: "
      FORKLESS = "%<account>s has no fork of Microsoft's repository yet, and cutter can make it only with the token"

      def initialize(console, hub, account)
        @err = console.err
        @prompt = CommandLine::Prompt.new(console)
        @gh = hub
        @account = account
      end

      def agree(setup, given)
        @prompt.check("the token")
        RecipesAccount::Login.check(@gh)
        CommandLine::Relayed.refusing { answered(asked(setup), setup, given) }
      end

      private

      def answered(token, setup, given) = token.empty? ? kept(setup) : given.enter(token, setup)

      def asked(setup)
        held = held?(setup)
        @err.puts(format(STEPS, account: setup.account, page: PAGE))
        @prompt.secret(held ? format(KEPT, secret: setup.secret) : ASKED).strip
      end

      def held?(setup)
        # gh lists no secrets of an environment that isn't there.
        guard = RecipesAccount::Guard.new(@gh, setup.project, setup.environment)
        guard.there? && RecipesAccount::Secret.of(@gh, setup).there?
      end

      def kept(setup)
        raise CommandLine::Refusal, "it got no token" unless held?(setup)
        raise CommandLine::Refusal, format(FORKLESS, account: setup.account) unless @account.fork?
      end
    end
  end
end
