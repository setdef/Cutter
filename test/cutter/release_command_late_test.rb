# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"
require "support/issue_changes"
require "support/later_commit"

class ReleaseCommandLateTest < CommandTestCase
  include IssueChanges

  # Trunk's changelog once a commit that adds an entry was rebased over
  # v0.4.0's record commit.
  LATE = "#{InvoiceChangelog::RECORDED}- `invoice send` retries.\n".freeze
  ENTRY = "\"`invoice send` retries.\" under ## [0.4.0]"
  WARNING = "CHANGELOG.md lists #{ENTRY}, which v0.4.0 didn't list, and no commit that changed more than " \
            "documentation added it, so Cutter releases nothing for it".freeze

  def test_previews_a_release_of_an_entry_that_a_commit_of_code_added
    rebased("lib/invoice.rb")

    assert_equal [0, "5b0c1d2 would release as v0.4.1: CHANGELOG.md lists no new entry under Unreleased. Cutter " \
                     "counts #{ENTRY} in CHANGELOG.md at 5b0c1d2 as new, since v0.4.0 didn't list it and a commit " \
                     "that changed more than documentation added it.\n"], [run_with(LaterCommit::TRUNK), summary]
  end

  def test_files_nothing_for_an_entry_it_releases
    rebased("lib/invoice.rb")
    run_with(filing)

    assert_empty filed_titles
  end

  def test_warns_of_an_entry_that_only_a_commit_of_documentation_added
    rebased("README.md")
    run_with(LaterCommit::TRUNK)

    assert_equal ["Nothing to release: CHANGELOG.md at 5b0c1d2 lists nothing new since v0.4.0.\n#{WARNING}.\n",
                  "::warning::#{WARNING}\n"], [summary, annotations]
  end

  def test_files_an_issue_that_names_the_entry
    rebased("README.md")

    assert_equal [0, ["No release lists an entry under ## [0.4.0] in `CHANGELOG.md`"]],
                 [run_with(filing), filed_titles]
    assert_includes body, "```text\n#{WARNING}\n```"
  end

  def test_says_in_the_issue_that_a_person_closes_it
    rebased("README.md")
    run_with(filing)

    assert body.end_with?("Cutter updates this issue while the problem lasts, and never closes it.")
  end

  private

  def filing = { **LaterCommit::TRUNK, "CUTTER_ISSUES" => "true" }

  def body = tracker.changes.fetch(0).body

  def rebased(path)
    held = LaterCommit.invoice(LATE)
    @github = FakeGitHub.new(**held, files: held.fetch(:files).merge(["CHANGELOG.md", LaterCommit::SHA] => LATE),
                                     changed: { LaterCommit::SHA => ["CHANGELOG.md", path] })
  end
end
