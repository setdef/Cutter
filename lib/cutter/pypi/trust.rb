# frozen_string_literal: true

module Cutter
  module PyPI
    class Trust
      # The audience PyPI takes a GitHub Actions token for.
      AUDIENCE = "pypi"

      def initialize(id_token, index, step)
        @id_token = id_token
        @index = index
        @step = step
      end

      def token
        # PyPI takes each of GitHub's tokens once, and its own lasts 15
        # minutes, so each release gets one.
        masked(@index.token(masked(@id_token.for(AUDIENCE))))
      end

      private

      def masked(secret)
        @step.mask(secret)
        secret
      end
    end
  end
end
