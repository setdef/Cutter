# frozen_string_literal: true

require_relative "../patience"
require_relative "../unpublishable"
require_relative "../winget/community"

module Cutter
  module WinGetAccount
    class Account
      # GitHub makes a fork after it has answered. How often, and how long
      # apart in seconds, Cutter looks for it: for 5 minutes.
      LOOKS = 60
      PAUSE = 5

      def initialize(name, given, patience: Patience.new(LOOKS, PAUSE))
        @name = name
        @given = given
        @patience = patience
      end

      def fork? = found ? true : false

      def fork
        path = "repos/#{WinGet::Community::REPOSITORY}/forks"
        @given.connection.request("POST", path, body: { default_branch_only: true }).check
        @patience.seek { found } || raise(Unpublishable, "GitHub hasn't made the fork yet; run this again")
      end

      private

      def found = @given.connection.request("GET", "repos/#{@name}/winget-pkgs").found_json
    end
  end
end
