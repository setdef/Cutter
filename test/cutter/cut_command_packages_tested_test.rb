# frozen_string_literal: true

require "test_helper"
require "support/cut_packages_test_case"

class CutCommandPackagesTestedTest < CutPackagesTestCase
  TESTED = "tag-tested-commits-only: true\n#{VersionPackagesTestCase::PACKAGES}".freeze

  def test_gives_the_runs_commit_for_the_package_that_states_its_version
    billing(TESTED, "1.3.0")
    cut

    assert_equal [[], SHA, '{"receipt/":"1.3.0"}'], [written, *ran.outputs.values_at("commit", "versions")]
    assert_equal({ "tags" => ["receipt/v1.3.0"], "cut" => SHA }, ran.recorded)
  end
end
