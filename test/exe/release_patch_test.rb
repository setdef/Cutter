# frozen_string_literal: true

require "test_helper"
require "support/patch_release_run"

class ReleasePatchExecutableTest < Minitest::Test
  REPO = CannedRelease::REPO

  def test_succeeds_for_a_patch_tag_on_the_release_branch_of_its_minor_version
    assert_equal 0, PatchReleaseRun.run.status
  end

  def test_publishes_the_release
    assert_equal "PATCH #{REPO}/releases/5", PatchReleaseRun.run.publishing.last
  end

  def test_creates_the_release_of_the_tag_with_the_fix_as_its_notes
    draft = PatchReleaseRun.run.requests.find { it.line == "POST #{REPO}/releases" }.json

    assert_equal ["v1.0.1", "Invoice 1.0.1", "### Fixed\n\n#{PatchChangelog::VOID}\n"],
                 draft.values_at("tag_name", "name", "body")
  end
end
