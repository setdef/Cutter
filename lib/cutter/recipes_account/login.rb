# frozen_string_literal: true

require_relative "../command_line/refusal"

module Cutter
  module RecipesAccount
    module Login
      MISSING = "gh has no login for github.com; run gh auth login, then run this again (gh auth status: %<reason>s)"
      FAILED = "gh auth status failed; run this again after you fix this: %<reason>s"

      def self.check(hub)
        said = hub.run(%w[auth status --hostname github.com])
        return if said.done?

        raise CommandLine::Refusal, format(said.logged_out? ? MISSING : FAILED, reason: said.reason)
      end
    end
  end
end
