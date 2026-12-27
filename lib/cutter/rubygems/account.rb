# frozen_string_literal: true

require "uri"
require_relative "../concealed"

module Cutter
  module RubyGems
    class Account
      include Concealed

      # The seconds a key lasts. RubyGems.org asks for no second factor at
      # each use of a key made to last less than 15 minutes, and has no
      # request that deletes one sooner.
      LASTS = 600
      # What the key may do, and the name RubyGems.org lists it under.
      KEY = { "name" => "cutter connect", "push_rubygem" => true, "configure_trusted_publishers" => true }.freeze
      LINKS = "api/v1/webauthn_verification"

      def initialize(api, name, password)
        @api = api
        @basic = "Basic #{["#{name}:#{password}"].pack('m0')}"
      end

      def key(now, code = "")
        form = URI.encode_www_form({ **KEY, "expires_at" => (now + LASTS).utc.strftime("%FT%TZ") })
        @api.post("api/v1/api_key", form, code.empty? ? headers : { **headers, "OTP" => code })
      end

      def link = @api.post(LINKS, "", headers)

      def linked(token) = @api.get("#{LINKS}/#{token}/status.json", headers)

      private

      def headers = { "Authorization" => @basic }
    end
  end
end
