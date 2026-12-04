# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandRewordedTest < CommandTestCase
  BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze
  # v0.3.2's fix, reworded before its record commit, with a fix written
  # right after it, which may be new.
  FIXED = <<~MARKDOWN
    ### Fixed

    - `invoice void` no longer fails on an invoice without lines.
    - `invoice void` keeps the invoice's number.
  MARKDOWN
  DOUBT = "Cutter can't tell whether \"`invoice void` no longer fails on an invoice without lines.\" and " \
          "\"`invoice void` keeps the invoice's number.\" in CHANGELOG.md at 4f2a9c1 are new entries or some of " \
          "v0.3.2's reworded or moved, so it counts them as v0.3.2's"

  def test_says_why_it_releases_nothing_for_entries_it_cannot_tell_from_reworded_ones
    tagged("## [Unreleased]\n\n#{FIXED}")

    assert_equal [0, "Nothing to release: CHANGELOG.md at 4f2a9c1 lists nothing new since v0.3.2; #{DOUBT}.\n"],
                 [run_with(BRANCH), summary]
  end

  def test_says_which_entries_it_cannot_tell_from_reworded_ones_beside_the_version
    tagged("## [Unreleased]\n\n### Added\n\n- `invoice export` writes a CSV file.\n\n#{FIXED}")
    run_with(BRANCH)

    assert summary.start_with?("4f2a9c1 would release as v0.3.3: CHANGELOG.md lists 1 new entry under Unreleased, " \
                               "under Added. #{DOUBT}.\n")
  end

  def test_warns_of_entries_it_cannot_tell_from_reworded_ones_once_it_publishes
    tagged("## [Unreleased]\n\n### Changed\n\n- **Breaking:** `invoice total` rounds to cents.\n\n#{FIXED}")
    run_with

    assert_equal ["Published the release v0.4.0 of #{SHA}.\n#{DOUBT}.\n", "::warning::#{DOUBT}\n"],
                 [summary, annotations]
  end

  private

  def tagged(changelog)
    files = InvoiceRepository::HELD.fetch(:files).merge(["CHANGELOG.md", SHA] => changelog)
    @github = FakeGitHub.new(**InvoiceRepository::HELD, jobs: PASSED, files:)
  end
end
