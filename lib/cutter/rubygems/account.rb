# frozen_string_literal: true

require "uri"
require_relative "../concealed"
require_relative "link_answer"
require_relative "sign_in_answer"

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
      LINK = %r{\Ahttps://[^/\s]+/\S+\z}

      def initialize(api, name, password)
        @api = api
        @headers = { "Authorization" => "Basic #{["#{name}:#{password}"].pack('m0')}" }
      end

      def key(clock: Time)
        answer = signed_in(clock)
        # The person's code comes first, so that the key's time leaves out what
        # they took to give it.
        answer = signed_in(clock, "OTP" => yield) if answer.code_wanted?
        answer.key
      end

      def link
        reply = @api.post(LINKS, "", @headers).granted
        reply.text.strip[LINK] or raise reply.refusal("the answer is no link Cutter can read")
      end

      def linked(token) = LinkAnswer.new(@api.unlogged.get("#{LINKS}/#{token}/status.json", @headers))

      private

      def signed_in(clock, code = {})
        ends = (clock.now + LASTS).utc.strftime("%FT%TZ")
        form = URI.encode_www_form({ **KEY, "expires_at" => ends })
        SignInAnswer.new(@api.post("api/v1/api_key", form, @headers.merge(code)))
      end
    end
  end
end
