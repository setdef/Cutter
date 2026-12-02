# frozen_string_literal: true

require "test_helper"
require "support/package_command_test_case"
require "support/package_patch_repository"

class ReleaseCommandPackagePatchTest < PackageCommandTestCase
  def test_releases_a_package_patch_tag_from_the_release_branch_after_its_prefix
    github_with(**PackagePatchRepository::HELD)
    status = run_with("GITHUB_REF_NAME" => "invoice/v1.0.1")

    assert_equal [0, [["invoice/v1.0.1", "### Fixed\n\n#{PatchChangelog::VOID}\n"]]],
                 [status, github.published.map { [it.tag, it.notes] }]
  end

  def test_releases_nothing_from_the_release_branch_of_another_package
    github_with(**PackagePatchRepository::HELD, branches: { "receipt/release/1.0" => [SHA] })

    assert_equal [1, "invoice/v1.0.1 points at 4f2a9c1, which is on neither trunk nor invoice/release/1.0\n"],
                 [run_with("GITHUB_REF_NAME" => "invoice/v1.0.1"), summary]
  end
end
