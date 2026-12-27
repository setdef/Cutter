# frozen_string_literal: true

require "test_helper"
require "support/own_cut_packages_test_case"

class OwnCutAgainTest < OwnCutPackagesTestCase
  FIRST = FirstTry::COMMIT

  def test_releases_the_package_that_is_left_from_the_commit_that_the_first_try_cut
    run_again(TAGS, %w[0.4.0 1.3.0])

    assert_equal [[], [["receipt/v1.3.0", FIRST]]], [github.cut, created]
  end

  def test_cuts_a_commit_with_both_versions_when_the_first_one_lacks_the_package_that_is_left
    run_again(["invoice/v0.4.0"], %w[0.4.0 1.2.0])

    assert_equal [["chore: write invoice/v0.4.0, receipt/v1.3.0 into the version files"], [["receipt/v1.3.0", CUT]]],
                 [github.cut.map(&:message), created]
  end

  private

  def run_again(tags, versions)
    run_in(**BillingRepository::HELD, **FirstTry::HELD, commits: FirstTry.commits(FIRST => tags, CUT => TAGS),
                                                        files: texts(FIRST => versions, CUT => %w[0.4.0 1.3.0]))
  end
end
