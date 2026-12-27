# frozen_string_literal: true

module Cutter
  module WinGetAccount
    class Credential
      SCOPE = "public_repo"

      def self.unfit(scopes)
        "that token has #{scopes.empty? ? 'no scope' : "the scopes #{scopes}"}; make a classic one with " \
          "#{SCOPE} alone, the one that a request in Microsoft's repository needs"
      end

      def initialize(connection, setup)
        @connection = connection
        @setup = setup
      end

      def problem = stranger || reach || right

      private

      def account = @setup.account

      def user = @user ||= @connection.request("GET", "user")

      def stranger
        found = user.json.fetch("login")
        "that token is one of #{found}, and .config/cutter.yml gives the account #{account}" unless
          found.casecmp?(account)
      end

      def reach
        user.scopes.join(", ").then { it == SCOPE ? nil : Credential.unfit(it) }
      end

      def right
        project = @setup.project
        found = @connection.request("GET", "repos/#{project}").json
        # Whoever has the token could release the project then.
        return unless found.dig("permissions", "push")

        "#{account} can write to #{project}, and so could whoever has the token; take that right away, or use " \
          "another account"
      end
    end
  end
end
