# frozen_string_literal: true

require "English"
require_relative "../github/error"
require_relative "unready"

module Cutter
  module WinGet
    class Token
      AGAIN = "run `cutter connect winget`, and then this job again"
      MISSING = "the job got no token of the account that proposes the app: #{AGAIN}".freeze

      def initialize(connection, given)
        @connection = connection
        @given = given
      end

      def check(account)
        raise Unready, MISSING unless @given

        found = owner
        return if found.casecmp?(account)

        raise Unready, "the token is one of #{found}, and .config/cutter.yml gives the account #{account}: #{AGAIN}"
      end

      private

      def owner
        @connection.request("GET", "user").rejecting(GitHub::Denied).json.fetch("login")
      rescue GitHub::Denied
        raise Unready, "GitHub refuses the token of the account that proposes the app: #{AGAIN}"
      end
    end
  end
end
