# frozen_string_literal: true

require "test_helper"
require "support/own_cut_packages_test_case"

class OwnCutPackagesTest < OwnCutPackagesTestCase
  def test_releases_every_package_from_one_commit
    run_own(TAGS, %w[0.4.0 1.3.0])

    assert_equal [1, TAGS.map { [it, CUT] }], [github.cut.size, created]
  end

  def test_leaves_a_reverted_package_out_of_the_commit
    run_own(["receipt/v1.3.0"], %w[0.3.2 1.3.0], **REVERTED)

    assert_equal [["chore: write receipt/v1.3.0 into the version files"], [["receipt/v1.3.0", CUT]]],
                 [github.cut.map(&:message), created]
    assert_includes annotations, "9d8e7f6 on trunk reverts 4f2a9c1, so Cutter doesn't release invoice/v0.4.0"
  end
end
