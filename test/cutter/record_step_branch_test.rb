# frozen_string_literal: true

require "test_helper"
require "support/patch_record_test_case"

class RecordStepBranchTest < PatchRecordTestCase
  def test_records_on_the_release_branch_and_then_on_trunk
    assert_equal [0, [FakeGitHub::Started.new("ci.yml", BRANCH), FakeGitHub::Started.new("ci.yml", "trunk")]],
                 [record, started]
  end

  def test_dates_the_fix_and_the_release_the_branch_was_cut_at_on_the_release_branch
    record

    assert_equal <<~MARKDOWN, pushed_file("CHANGELOG.md")
      ## [Unreleased]

      ## [1.0.1] - 2026-11-27

      ### Fixed

      #{PatchChangelog::VOID}

      ## [1.0.0] - 2026-11-01

      ### Added

      - `invoice export` writes a CSV file.

      [Unreleased]: https://github.com/acme/invoice/compare/v1.0.1...HEAD
      [1.0.1]: https://github.com/acme/invoice/releases/tag/v1.0.1
      [1.0.0]: https://github.com/acme/invoice/releases/tag/v1.0.0
    MARKDOWN
  end

  def test_adds_the_dated_section_to_trunk_and_keeps_the_fix_under_unreleased
    record

    assert_equal <<~MARKDOWN, trunk.pushed.last.files.fetch("CHANGELOG.md")
      ## [Unreleased]

      ### Added

      - `invoice import` reads a CSV file.

      ### Fixed

      #{PatchChangelog::VOID}

      ## [1.0.1] - 2026-11-27

      ### Fixed

      #{PatchChangelog::VOID}

      ## [1.0.0] - 2026-11-01

      ### Added

      - `invoice export` writes a CSV file.

      [Unreleased]: https://github.com/acme/invoice/compare/v1.0.0...HEAD
      [1.0.1]: https://github.com/acme/invoice/releases/tag/v1.0.1
      [1.0.0]: https://github.com/acme/invoice/releases/tag/v1.0.0
    MARKDOWN
  end

  def test_commits_to_trunk_with_the_same_message
    record

    assert_equal ["chore: record v1.0.1 in the changelog"] * 2, [*pushed, *trunk.pushed].map(&:message)
  end

  def test_runs_the_record_command_on_the_release_branch_alone
    record

    assert_equal [{ "CUTTER_VERSION" => "1.0.1", "CUTTER_PREVIOUS_VERSION" => "1.0.0",
                    "CUTTER_CHANGELOG" => "CHANGELOG.md" }], command.runs
  end

  def test_says_which_commit_it_recorded_in_on_each_branch
    record

    assert_equal "Recorded v1.0.1 on #{BRANCH} in #{checkout.tip}, and started ci.yml there.\n" \
                 "Recorded v1.0.1 on trunk in #{trunk.tip}, and started ci.yml there.\n" \
                 "Created stable at 4f2a9c1, the commit of v1.0.1.\n", summary
  end
end
