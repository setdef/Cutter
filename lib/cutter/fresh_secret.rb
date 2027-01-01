# frozen_string_literal: true

require_relative "concealed"

module Cutter
  class FreshSecret
    include Concealed

    # How many seconds before a secret ends another one is minted: a request or
    # a push that starts with a secret has to end with it, and the runner's
    # clock may be behind the clock of the site that gave the secret.
    MARGIN = 300

    def initialize(step, clock, &mint)
      @mint = mint
      @step = step
      @clock = clock
      @held = nil
    end

    def value
      # A secret is minted when it is first needed, so a run that never needs
      # one asks nobody for it. Its time tells when to mint another: a refusal
      # wouldn't, since a site refuses for other causes too.
      held = @held
      (held&.outlasts?(@clock.now + MARGIN) ? held : (@held = minted)).value
    end

    private

    def minted = @mint.call.tap { @step.mask(it.value) }
  end
end
