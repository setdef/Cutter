# frozen_string_literal: true

require "test_helper"
require "support/trunk_checkout_test_case"

class CheckoutReleasedAloneTest < TrunkCheckoutTestCase
  VERSION = "chore: write v2.0.0-beta.1 into the version files"

  def setup
    super
    trunk.push_to("refs/tags/v2.0.0-beta.1", { "VERSION" => "2.0.0-beta.1\n" }, VERSION)
    checkout.fetch
    checkout.put("VERSION", "2.0.0-beta.1\n")
    checkout.continue_from(tagged("v2.0.0-beta.1"))
  end

  def test_has_nothing_to_commit_over_a_released_commit_with_the_same_files
    assert_empty checkout.stage
  end

  def test_pushes_the_released_commit
    checkout.push

    assert_equal VERSION, subjects.first
  end
end
