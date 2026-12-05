# frozen_string_literal: true

require "cutter/git"
require "support/fake_checkout"

class UnfetchedCheckout < FakeCheckout
  def fetch = raise(Cutter::Unfetched, "git fetch failed")
end
