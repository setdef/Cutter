# frozen_string_literal: true

require_relative "../concealed"
require_relative "../fresh_secret"
require_relative "key_exchange"

module Cutter
  module RubyGems
    class TrustedPublishing
      include Concealed

      def initialize(id_token, host, step, clock: Time)
        @host = host
        exchange = KeyExchange.new(id_token, host, step, clock)
        @key = FreshSecret.new(step, clock) { exchange.key }
      end

      def push(bytes) = @host.push(@key.value, bytes)
    end
  end
end
