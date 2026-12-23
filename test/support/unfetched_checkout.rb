# frozen_string_literal: true

require "cutter/git"
require "support/fake_checkout"

class UnfetchedCheckout < FakeCheckout
  def initialize(stderr)
    # What git wrote on standard error when the fetch failed.
    super({})
    @stderr = stderr
  end

  def fetch = raise(Cutter::GitFailure.new("git fetch failed", stderr: @stderr))
end
