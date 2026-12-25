# frozen_string_literal: true

require "test_helper"
require "support/patch_record_run"

class RecordPatchExeTest < Minitest::Test
  # Trunk's fix stays under Unreleased, and the dated section follows it.
  TRUNK_START = /\A## \[Unreleased\]\n\n### Added\n.*#{Regexp.escape(PatchChangelog::VOID)}\n\n## \[1\.0\.1\] - /m
  def test_passes
    assert_equal 0, PatchRecordRun.run.status
  end

  def test_pushes_a_record_commit_to_the_release_branch_and_to_trunk
    subjects = PatchRecordRun.run.logs.values.map { it.split(" <").first }

    assert_equal ["chore: record v1.0.1 in the changelog"] * 2, subjects
  end

  def test_dates_the_fix_on_the_release_branch
    assert PatchRecordRun.run.changelogs.fetch(PatchRepository::BRANCH)
                         .start_with?("## [Unreleased]\n\n## [1.0.1] - ")
  end

  def test_dates_the_release_the_branch_was_cut_at_on_the_release_branch
    assert_includes PatchRecordRun.run.changelogs.fetch(PatchRepository::BRANCH), "\n## [1.0.0] - 2026-11-01\n"
  end

  def test_adds_the_dated_section_to_trunk_below_its_unreleased_fix
    assert_match TRUNK_START, PatchRecordRun.run.changelogs.fetch("trunk")
  end

  def test_runs_the_record_command_on_the_release_branch_alone
    versions = PatchRecordRun.run.versions

    assert_equal "1.0.1\n", versions.fetch(PatchRepository::BRANCH)
    refute_includes versions.fetch("trunk"), "1.0.1"
  end

  def test_starts_ci_on_the_release_branch_and_then_on_trunk
    assert_equal [PatchRepository::BRANCH, "trunk"], PatchRecordRun.run.dispatched
  end
end
