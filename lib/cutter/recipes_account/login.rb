# frozen_string_literal: true

require_relative "../command_line/refusal"
require_relative "gh"

module Cutter
  module RecipesAccount
    module Login
      MISSING = "gh has no login for github.com; run gh auth login, then run this again (gh auth status: %<reason>s)"
      FAILED = "gh auth status failed; run this again after you fix this: %<reason>s"

      def self.check(hub)
        said = status(hub)
        raise CommandLine::Refusal, format(MISSING, reason: said.reason) unless said.done?
      end

      def self.there?(hub)
        status(hub).done?
      rescue Gh::Missing
        false
      end

      def self.status(hub)
        said = hub.run(%w[auth status --hostname github.com])
        return said if said.done? || said.logged_out?

        raise CommandLine::Refusal, format(FAILED, reason: said.reason)
      end

      private_class_method :status
    end
  end
end
