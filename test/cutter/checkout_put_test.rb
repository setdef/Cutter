# frozen_string_literal: true

require "test_helper"
require "support/checkout_test_case"

class CheckoutPutTest < CheckoutTestCase
  def test_writes_a_file_in_a_folder_that_isnt_there
    checkout.put("Formula/invoice.rb", "class Invoice\n")

    assert_equal "class Invoice\n", File.binread(path("Formula/invoice.rb"))
  end

  def test_writes_nothing_outside_the_checkout_or_through_a_symbolic_link
    File.symlink(path("docs"), path("Formula"))

    ["../invoice.rb", "Formula/invoice.rb"].each do |place|
      assert_equal "#{place} is no place for a file", assert_raises(ArgumentError) { checkout.put(place, "x") }.message
    end
  end
end
