# frozen_string_literal: true

require "test_helper"
require "support/checkout_test_case"
require "support/other_encoding"

class CheckoutTest < CheckoutTestCase
  def test_reads_a_file_in_a_folder
    assert_equal "## [Unreleased]\n", checkout.read("docs/CHANGELOG.md")
  end

  def test_reads_the_bytes_of_a_file_in_another_encoding_as_they_are
    File.binwrite(path("README.md"), OtherEncoding::CAFE)
    text = checkout.read("README.md")

    assert_equal [OtherEncoding::CAFE.b, false], [text.b, text.valid_encoding?]
  end

  def test_reads_no_file_outside_the_checkout
    assert_nil checkout.read("docs/../../README.md")
  end

  def test_reads_no_file_through_a_symbolic_link
    link = path("README.md")
    File.delete(link)
    File.symlink(path("docs/CHANGELOG.md"), link)

    assert_nil checkout.read("README.md")
  end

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
