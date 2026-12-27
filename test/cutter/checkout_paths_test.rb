# frozen_string_literal: true

require "test_helper"
require "support/trunk_checkout_test_case"

class CheckoutPathsTest < TrunkCheckoutTestCase
  def test_lists_the_files_it_can_read
    checkout.fetch
    File.symlink("README.md", File.join(work, "LINK.md"))
    checkout.stage

    assert_equal FILES.keys.sort, checkout.paths.sort
  end
end
