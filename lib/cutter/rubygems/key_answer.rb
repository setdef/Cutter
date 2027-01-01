# frozen_string_literal: true

require "time"
require_relative "../concealed"

module Cutter
  module RubyGems
    class KeyAnswer
      include Concealed

      # What RubyGems.org answers when it gives a key.
      GIVEN = "201"
      KEYLESS = "the answer holds no key Cutter can read"

      def initialize(reply)
        @reply = reply
      end

      def key
        # A message may go into an issue, where the runner hides nothing, so
        # it gives the status alone, and none of an answer about the token.
        raise @reply.refusal("") unless @reply.code == GIVEN

        String.try_convert(field("rubygems_api_key")) or raise @reply.refusal(KEYLESS)
      end

      def expires_at
        Time.iso8601(field("expires_at").to_s)
      rescue ArgumentError
        # The key works whether or not Cutter can read its time.
        nil
      end

      private

      def field(name) = Hash.try_convert(@reply.json).to_h[name]
    end
  end
end
