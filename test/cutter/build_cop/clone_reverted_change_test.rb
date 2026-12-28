# frozen_string_literal: true

require "test_helper"
require "support/clone_test_case"
require "support/invoice_changelog"

class CloneRevertedChangeTest < CloneTestCase
  # Somebody reverted a change of v0.4.0 and left Cutter's commit for it, which
  # the build cop then takes back.
  EXPORT = "### Added\n\n- `invoice export` writes a CSV file.\n\n"
  HISTORY = "## [0.3.2] - 2026-11-01\n"

  def test_brings_back_the_other_changes_and_not_the_reverted_one
    # The entry stood among others, so git reverted the change by itself.
    assert_equal InvoiceChangelog::TAGGED.sub(EXPORT, ""),
                 left_of(InvoiceChangelog::TAGGED, InvoiceChangelog::RECORDED)
  end

  def test_leaves_no_empty_heading_of_the_version
    assert_equal "## [Unreleased]\n\n#{HISTORY}",
                 left_of("## [Unreleased]\n\n#{EXPORT}#{HISTORY}",
                         "## [Unreleased]\n\n## [0.4.0] - 2026-11-28\n\n#{EXPORT}#{HISTORY}")
  end

  private

  def left_of(waiting, dated)
    record(waiting, "feat: export")
    made = record(dated, "chore: release v0.4.0")
    record(dated.sub(EXPORT, ""), "revert: feat: export")
    take_back(made)
    trunk.file("CHANGELOG.md")
  end

  def take_back(commit)
    clone.revert(commit, "revert: chore: release v0.4.0")
    clone.push
  end

  def record(text, message)
    trunk.push({ "CHANGELOG.md" => text }, message)
    tip
  end
end
