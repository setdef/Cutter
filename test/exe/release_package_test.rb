# frozen_string_literal: true

require "test_helper"
require "support/package_release_run"

class ReleasePackageTest < Minitest::Test
  def test_publishes_the_packages_tag_with_its_name_in_the_title
    run = PackageReleaseRun.run
    draft = run.requests.find { it.line == "POST #{CannedRelease::REPO}/releases" }.json

    assert_equal [0, "invoice/v0.4.0", "invoice 0.4.0"], [run.status, *draft.values_at("tag_name", "name")]
  end

  def test_asks_no_other_packages_release
    paths = PackageReleaseRun.run.requests.map(&:path)

    assert_empty(paths.grep(/receipt/))
  end
end
