# frozen_string_literal: true

require "test_helper"
require "support/cut_packages_test_case"
require "support/first_try"

class CutCommandPackagesAgainTest < CutPackagesTestCase
  def test_gives_the_commit_that_an_earlier_try_cut_for_a_package_that_is_left
    billing(**FirstTry.with(FirstTry::BOTH))
    cut

    assert_equal [[], FirstTry::COMMIT, '{"receipt/":"1.3.0"}'], [written, *ran.outputs.values_at("commit", "versions")]
  end

  def test_writes_a_released_version_too_when_the_earlier_commit_lacks_the_package_that_is_left
    billing(**FirstTry.with(["invoice/v0.4.0"]))
    cut

    assert_equal ["chore: write invoice/v0.4.0, receipt/v1.3.0 into the version files"], written.map(&:first)
  end
end
