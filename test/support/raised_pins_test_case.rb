# frozen_string_literal: true

require "support/checkout_test_case"
require "support/pin_text"
require "tasks/raised_pins"

class RaisedPinsTestCase < CheckoutTestCase
  include PinText

  private

  def pinned(text)
    trunk.push("README.md" => text)
    checkout.fetch
    RaisedPins.new(checkout, "0.3.0", NEW_COMMIT)
  end
end
