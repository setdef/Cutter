# frozen_string_literal: true

require "test_helper"
require "support/proven_test_case"

class ProvenBringingTest < ProvenTestCase
  # Cutter released v0.4.0 from WRITTEN, a version commit that no run tested.
  WRITTEN = "9c8b7a6#{'0' * 33}".freeze
  RECORD = Cutter::CutterCommit.record("v0.4.0").to_s
  LISTED = "## [Unreleased]\n\n### Added\n\n- Reads CSV.\n"
  RECORDED = "## [Unreleased]\n\n## [0.4.0] - 2026-12-09\n\n### Added\n\n- Reads CSV.\n"
  BROUGHT = "it records v0.4.0 in CHANGELOG.md, writes it into the version files, and changes nothing else"

  def test_proves_a_record_commit_that_brings_the_version
    bring("0.4.0")

    assert_proven(BROUGHT, "version")
  end

  def test_doubts_a_record_commit_that_writes_another_version
    bring("0.5.0")

    assert_doubted("it changes #{GEM}, where a commit that records a release changes only CHANGELOG.md and the " \
                   "version files' lines that state a version, from lower ones")
  end

  def test_proves_a_record_commit_on_the_released_commit_by_the_run_that_released_it
    on_the_released_commit

    assert_equal ["proven=true\nrun-id=5\nkind=record\n",
                  "4f2a9c1 proves nothing new: it records v0.4.0 in CHANGELOG.md and changes nothing else, and every " \
                  "job of its parent's parent's run [5](#{URL}/5) passed.\n"], ran.take(2)
  end

  def test_doubts_a_record_commit_on_a_version_commit_that_changes_more
    on_the_released_commit("README.md" => "Invoice\n")

    assert_doubted("ci.yml has no run for a push or a dispatch of the parent, 9c8b7a6")
  end

  def test_doubts_a_record_commit_on_a_commit_that_no_run_tested
    hold(RECORD, { PARENT => tree(LISTED, "0.4.0"), SHA => tree(RECORDED, "0.4.0") },
         others: { PARENT => ["docs: name the project", [TAGGED]] }, listings: [[]])

    assert_doubted("ci.yml has no run for a push or a dispatch of the parent, 3e1d2c4")
  end

  private

  def bring(version)
    hold(RECORD, { PARENT => tree(LISTED, "0.3.2"), SHA => tree(RECORDED, version) })
  end

  def on_the_released_commit(added = {})
    write = [Cutter::CutterCommit.version(["v0.4.0"]).to_s, [PARENT]]
    hold(RECORD, { PARENT => tree(LISTED, "0.3.2"), WRITTEN => tree(LISTED, "0.4.0").merge(added),
                   SHA => tree(RECORDED, "0.4.0").merge(added) },
         parents: [WRITTEN], others: { WRITTEN => write }, listings: [[], [ProvenRuns.seen(5)]])
  end

  def tree(changelog, version)
    { settings_file => "changelog: CHANGELOG.md\n#{declared}", "CHANGELOG.md" => changelog, GEM => ruby(version) }
  end
end
