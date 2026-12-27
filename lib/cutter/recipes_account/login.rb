# frozen_string_literal: true

require_relative "../command_line/refusal"

module Cutter
  module RecipesAccount
    module Login
      MISSING = "gh has no login for github.com; run gh auth login, then run this again"

      def self.check(hub)
        raise CommandLine::Refusal, MISSING unless hub.run(%w[auth status --hostname github.com]).done?
      end
    end
  end
end
