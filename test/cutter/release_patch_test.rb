# frozen_string_literal: true

require "test_helper"
require "support/patch_repository"
require "support/release_test_case"

class ReleasePatchTest < ReleaseTestCase
  def test_releases_a_patch_on_the_release_branch_of_its_minor_version
    github_with(**PatchRepository::HELD, jobs: PASSED)

    assert_nil problem("v1.0.1")
  end

  def test_stops_a_minor_release_on_a_release_branch
    github_with(**PatchRepository::HELD, jobs: PASSED, branches: { "release/1.1" => [COMMIT] })

    assert_equal "v1.1.0 points at 4f2a9c1, which is on no branch Cutter releases from", problem("v1.1.0")
  end
end
