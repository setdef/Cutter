# frozen_string_literal: true

require "test_helper"
require "support/patch_record_run"

class RecordPackagePatchTest < Minitest::Test
  PACKAGE = PatchScenario::PACKAGE

  def test_dates_the_fix_in_the_packages_changelog_on_the_release_branch
    changelog = PatchRecordRun.run(PACKAGE).changelogs.fetch(PackagePatchRepository::BRANCH)

    assert changelog.start_with?("## [Unreleased]\n\n## [1.0.1] - ")
  end

  def test_adds_the_dated_section_to_the_packages_changelog_on_trunk
    assert_includes PatchRecordRun.run(PACKAGE).changelogs.fetch("trunk"), "\n## [1.0.1] - "
  end

  def test_runs_the_record_command_on_the_release_branch_alone
    versions = PatchRecordRun.run(PACKAGE).versions

    assert_equal "1.0.1\n", versions.fetch(PackagePatchRepository::BRANCH)
    refute_includes versions.fetch("trunk"), "1.0.1"
  end

  def test_starts_ci_on_the_release_branch_and_then_on_trunk
    assert_equal [PackagePatchRepository::BRANCH, "trunk"], PatchRecordRun.run(PACKAGE).dispatched
  end
end
