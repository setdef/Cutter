# frozen_string_literal: true

require_relative "../concealed"
require_relative "../expiring_secret"

module Cutter
  module RubyGems
    class KeyExchange
      include Concealed

      # The audience RubyGems.org takes a GitHub Actions token for.
      AUDIENCE = "rubygems.org"

      # The seconds that a key works, as RubyGems.org's
      # app/controllers/api/v1/oidc/trusted_publisher_controller.rb makes it,
      # for an answer that gives no time.
      LIFETIME = 900

      def initialize(id_token, host, step, clock)
        @id_token = id_token
        @host = host
        @step = step
        @clock = clock
      end

      def key
        # RubyGems.org takes each of GitHub's ID tokens for one key alone, so
        # another key takes another token.
        token = @id_token.for(AUDIENCE).tap { @step.mask(it) }
        asked = @clock.now
        answer = @host.key(token)
        ExpiringSecret.new(answer.key, answer.expires_at || (asked + LIFETIME))
      end
    end
  end
end
