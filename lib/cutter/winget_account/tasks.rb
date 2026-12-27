# frozen_string_literal: true

require_relative "../recipes_account/guard"
require_relative "../recipes_account/secret"
require_relative "../recipes_account/task"

module Cutter
  module WinGetAccount
    class Tasks
      def initialize(hub, setup, given)
        @gh = hub
        @setup = setup
        @given = given
      end

      def to_a(rules, account)
        guard = RecipesAccount::Guard.new(@gh, @setup.project, @setup.environment).task(rules)
        [guard, (copy(account) unless account.fork?), secret].compact
      end

      private

      def name = @setup.account

      def copy(account)
        RecipesAccount::Task.new("#{name}/winget-pkgs", "fork microsoft/winget-pkgs there, as the account",
                                 "it is there") { account.fork }
      end

      def secret
        RecipesAccount::Task.new(@setup.secret, "keep the token of #{name} as this secret of the environment " \
                                                "#{@setup.environment}", "it holds a token of #{name}") do
          token = @given.token
          # A person who pressed Enter keeps the one that is there.
          RecipesAccount::Secret.of(@gh, @setup).set(token) unless token.empty?
        end
      end
    end
  end
end
