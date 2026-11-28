# frozen_string_literal: true

require "test_helper"
require "support/checkout_test_case"
require "support/other_encoding"

# What Checkout#read gives for a path, and for the files it must not read.
class CheckoutReadTest < CheckoutTestCase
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

  def test_reads_no_file_through_a_backslash_in_a_name
    # Windows takes the backslash for a separator, and a path from outside
    # must mean the same file everywhere.
    File.write(path("docs\\CHANGELOG.md"), "# Not trunk's\n")

    assert_nil checkout.read("docs\\CHANGELOG.md")
  end

  def test_reads_no_file_through_a_symbolic_link
    link = path("README.md")
    File.delete(link)
    File.symlink(path("docs/CHANGELOG.md"), link)

    assert_nil checkout.read("README.md")
  end
end
