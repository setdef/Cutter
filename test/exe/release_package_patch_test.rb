# frozen_string_literal: true

require "test_helper"
require "support/patch_release_run"

class ReleasePackagePatchTest < Minitest::Test
  PACKAGE = PatchScenario::PACKAGE

  def test_succeeds_for_a_packages_patch_tag_on_its_release_branch
    assert_equal 0, PatchReleaseRun.run(PACKAGE).status
  end

  def test_publishes_the_release
    assert_equal "PATCH #{CannedRelease::REPO}/releases/5", PatchReleaseRun.run(PACKAGE).publishing.last
  end
end
