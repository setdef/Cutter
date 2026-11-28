# frozen_string_literal: true

require "test_helper"
require "support/checkout_test_case"

class CheckoutTest < CheckoutTestCase
  def test_starts_each_fetch_from_trunk_alone
    left = path("left.txt")
    File.write(left, "left by a try")
    checkout.write("README.md", "# Changed\n")
    checkout.fetch

    assert_equal [false, "# Invoice\n"], [File.exist?(left), checkout.read("README.md")]
  end

  def test_fails_when_trunk_cannot_be_fetched_and_says_a_rerun_helps
    failure = assert_raises(Cutter::GitFailure) { checkout_of(path("missing.git")).fetch }

    assert_equal "git fetch failed; run the release job again to record it", failure.message
  end
end
