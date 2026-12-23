# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandRewordedTest < CommandTestCase
  BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze
  # v0.3.2's fix, which a commit of documentation reworded before its record
  # commit.
  FIXED = "### Fixed\n\n- `invoice void` no longer fails on an invoice without lines.\n"
  DOUBT = "Cutter counts \"`invoice void` no longer fails on an invoice without lines.\" in CHANGELOG.md at 4f2a9c1 " \
          "as v0.3.2's, since only commits that change documentation alone reworded it"

  def test_says_why_it_releases_nothing_for_an_entry_that_was_only_reworded
    tagged("## [Unreleased]\n\n#{FIXED}")

    assert_equal [0, "Nothing to release: CHANGELOG.md at 4f2a9c1 lists nothing new since v0.3.2; #{DOUBT}.\n"],
                 [run_with(BRANCH), summary]
  end

  def test_says_which_entry_was_only_reworded_beside_the_version
    tagged("## [Unreleased]\n\n### Added\n\n- `invoice export` writes a CSV file.\n\n#{FIXED}")
    run_with(BRANCH)

    assert summary.start_with?("4f2a9c1 would release as v0.3.3: CHANGELOG.md lists 1 new entry under Unreleased, " \
                               "under Added. #{DOUBT}.\n")
  end

  def test_warns_of_an_entry_that_was_only_reworded_once_it_publishes
    tagged("## [Unreleased]\n\n### Changed\n\n- **Breaking:** `invoice total` rounds to cents.\n\n#{FIXED}")
    run_with

    assert_equal ["Published the release v0.4.0 of #{SHA}.\n#{DOUBT}.\n", "::warning::#{DOUBT}\n"],
                 [summary, annotations]
  end

  private

  def tagged(changelog)
    files = InvoiceRepository::HELD.fetch(:files).merge(["CHANGELOG.md", SHA] => changelog)
    @github = FakeGitHub.new(**InvoiceRepository::HELD, jobs: PASSED, files:, changed: { SHA => ["CHANGELOG.md"] })
  end
end
