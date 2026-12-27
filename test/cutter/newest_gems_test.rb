# frozen_string_literal: true

require "test_helper"
require "support/newest_gems_test_case"

class NewestGemsTest < NewestGemsTestCase
  def test_finds_the_gem_of_each_package_in_the_release_of_its_highest_version
    assert_equal [["invoice", "1.1.0", %w[invoice-1.1.0.gem invoice-1.1.0-x86_64-linux.gem]],
                  ["receipt", "0.2.0", %w[receipt-0.2.0.gem]]],
                 newest(PACKAGES, RELEASE.call("invoice/v1.0.1", "invoice-1.0.1.gem"),
                        RELEASE.call("receipt/v0.2.0", "receipt-0.2.0.gem", "SHA256SUMS"),
                        RELEASE.call("invoice/v1.1.0", "invoice-1.1.0.gem", "invoice-1.1.0-x86_64-linux.gem"))
  end

  def test_leaves_out_a_package_that_the_project_has_no_more
    assert_equal ["invoice"], newest(PACKAGES, RELEASE.call("bill/v0.3.0", "bill-0.3.0.gem"),
                                     RELEASE.call("invoice/v1.0.0", "invoice-1.0.0.gem")).map(&:first)
  end

  def test_leaves_out_a_gem_that_the_newest_release_has_no_more
    assert_equal ["invoice"], newest(SOLE, RELEASE.call("v1.0.0", "invoice-1.0.0.gem", "bill-1.0.0.gem"),
                                     RELEASE.call("v1.1.0", "invoice-1.1.0.gem")).map(&:first)
  end
end
