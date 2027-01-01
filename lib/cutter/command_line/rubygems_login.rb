# frozen_string_literal: true

require_relative "../rubygems/account"
require_relative "../rubygems/owner"
require_relative "prompt"
require_relative "second_factor"
require_relative "security_key"

module Cutter
  module CommandLine
    class RubyGemsLogin
      def initialize(console, api)
        @prompt = Prompt.new(console)
        @err = console.err
        @api = api
      end

      def check = @prompt.check("your RubyGems.org password")

      def owner
        account = self.account
        RubyGems::Owner.new(@api, account.key { SecondFactor.new(@prompt, SecurityKey.new(account, @err)).code })
      end

      private

      def account
        name = @prompt.line("RubyGems.org username or email: ").strip
        RubyGems::Account.new(@api, name, @prompt.secret("RubyGems.org password (not shown): "))
      end
    end
  end
end
