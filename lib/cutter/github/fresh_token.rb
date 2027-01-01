# frozen_string_literal: true

require_relative "../concealed"

module Cutter
  module GitHub
    class FreshToken
      include Concealed

      # How many seconds before a token expires another one is minted: a
      # request or a push that starts with a token has to end with it, and
      # the runner's clock may be behind GitHub's.
      MARGIN = 300

      def initialize(installation, step, clock)
        @installation = installation
        @step = step
        @clock = clock
        @held = nil
      end

      def value
        # A token is minted when it is first needed, so a run that changes no
        # workflow file never asks GitHub for one. Its time tells when to
        # mint another: a refusal wouldn't, since a 401 has other causes too.
        held = @held
        (held&.outlasts?(@clock.now + MARGIN) ? held : (@held = mint)).value
      end

      private

      def mint = @installation.mint.tap { @step.mask(it.value) }
    end
  end
end
