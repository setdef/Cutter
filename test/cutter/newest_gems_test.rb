# frozen_string_literal: true

require "test_helper"
require "support/newest_gems_test_case"

class NewestGemsTest < NewestGemsTestCase
  def test_finds_each_gem_in_the_release_of_its_highest_version
    assert_equal [["invoice", "1.1.0", %w[invoice-1.1.0.gem invoice-1.1.0-x86_64-linux.gem]],
                  ["receipt", "0.2.0", %w[receipt-0.2.0.gem]]],
                 listed(["v1.0.1", "invoice-1.0.1.gem"],
                        ["v1.1.0", "invoice-1.1.0.gem", "invoice-1.1.0-x86_64-linux.gem"],
                        ["receipt/v0.2.0", "receipt-0.2.0.gem", "SHA256SUMS"])
  end

  def test_leaves_out_a_file_of_another_version_and_a_tag_that_cutter_releases_no_version_by
    assert_empty listed(["v1.0.0", "invoice-0.9.0.gem"], ["nightly", "invoice-1.0.0.gem"])
  end

  private

  def listed(*releases) = found { |stand_in| stand_in.on(RELEASES, releases.map { RELEASE.call(*it) }) }
end
