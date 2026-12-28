# frozen_string_literal: true

require "test_helper"
require "support/clone_test_case"
require "support/invoice_changelog"

class CloneOwnCommitTest < CloneTestCase
  LINKS = "\n[Unreleased]: https://github.com/acme/invoice/compare/v0.3.2...HEAD\n" \
          "[0.3.2]: https://github.com/acme/invoice/releases/tag/v0.3.2\n"
  WAITING = (InvoiceChangelog::TAGGED + LINKS).freeze
  DATED = (InvoiceChangelog::RECORDED + LINKS.sub("v0.3.2...HEAD\n", "v0.4.0...HEAD\n[0.4.0]: " \
                                                                     "https://github.com/acme/invoice/releases/tag/v0.4.0\n")).freeze
  LATER = "## [Unreleased]\n\n### Fixed\n\n- Another crash.\n"

  def test_takes_cutters_commit_back_when_nobody_pushed_since
    assert_equal [[], WAITING], [taken_back(released), trunk.file("CHANGELOG.md")]
  end

  def test_takes_it_back_beside_an_entry_that_somebody_added_since
    taken_back(released_and_passed)
    left = trunk.file("CHANGELOG.md")

    refute_includes left, "[0.4.0]"
    assert_includes left, "- Another crash."
    assert_includes left, "- `invoice export` writes a CSV file."
  end

  private

  def released
    # Cutter's commit for v0.4.0, on a change that waited for it.
    trunk.push({ "CHANGELOG.md" => WAITING, "VERSION" => "0.3.2\n" }, "feat: export")
    trunk.push({ "CHANGELOG.md" => DATED, "VERSION" => "0.4.0\n" }, "chore: release v0.4.0")
    tip
  end

  def released_and_passed
    # The same, once somebody pushed another change.
    released.tap { trunk.push({ "CHANGELOG.md" => DATED.sub("## [Unreleased]\n", LATER) }, "fix: another crash") }
  end

  def taken_back(commit)
    clone.revert(commit, "revert: chore: release v0.4.0").tap { clone.push if it.empty? }
  end
end
