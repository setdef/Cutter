# frozen_string_literal: true

module Cutter
  module RubyGems
    class TrustedPublishing
      # The audience RubyGems.org takes a GitHub Actions token for.
      AUDIENCE = "rubygems.org"

      def initialize(id_token, host, step)
        @id_token = id_token
        @host = host
        @step = step
        @key = nil
      end

      def push(bytes) = @host.push(key, bytes)

      private

      def key
        # One key serves every push of the run, so the job asks GitHub for
        # one token and RubyGems.org for one key, and the runner hides both
        # in the job's log.
        @key ||= masked(@host.key(masked(@id_token.for(AUDIENCE))))
      end

      def masked(secret)
        @step.mask(secret)
        secret
      end
    end
  end
end
