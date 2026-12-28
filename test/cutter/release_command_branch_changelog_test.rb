# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"
require "support/tokenless_github"

class ReleaseCommandBranchChangelogTest < CommandTestCase
  BRANCH = { "GITHUB_REF_TYPE" => "branch", "GITHUB_REF_NAME" => "trunk" }.freeze
  NOTHING = "commit=\nversion=\ntag=\npublished=false\nrecord=false\n"
  UNREAD = "CHANGELOG.md at 4f2a9c1 does not exist; set the changelog input to your changelog's path"
  WITHOUT_CHANGELOG = InvoiceRepository::HELD.merge(
    files: InvoiceRepository::HELD.fetch(:files).except(["CHANGELOG.md", InvoiceRepository::TAGGED])
  ).freeze

  def test_says_there_is_nothing_to_release_when_the_changelog_lists_nothing_new
    @github = FakeGitHub.new(**InvoiceRepository::HELD, jobs: PASSED, files: same_changelog_at_both_commits)
    status = run_with(BRANCH)

    assert_equal [0, "Nothing to release: CHANGELOG.md at 4f2a9c1 lists nothing new since v0.3.2.\n", NOTHING],
                 [status, summary, outputs]
  end

  def test_warns_instead_of_failing_when_the_changelog_cannot_be_read
    @github = FakeGitHub.new(**WITHOUT_CHANGELOG, jobs: PASSED)
    status = run_with(BRANCH)

    assert_equal [0, "::warning::#{UNREAD}\n", NOTHING], [status, annotations, outputs]
  end

  def test_escapes_the_warning_so_that_it_stays_on_one_line
    @github = FakeGitHub.new(**WITHOUT_CHANGELOG, jobs: PASSED)
    run_with(BRANCH.merge("CUTTER_CHANGELOG" => "100%\nlog.md"))

    assert_equal "::warning::100%25%0Alog.md at 4f2a9c1 does not exist; " \
                 "set the changelog input to your changelog's path\n", annotations
  end

  def test_says_in_the_summary_that_it_cannot_tell_what_the_commit_would_release_as
    @github = FakeGitHub.new(**WITHOUT_CHANGELOG, jobs: PASSED)
    run_with(BRANCH)

    assert_equal "Cutter can't tell what 4f2a9c1 would release as: #{UNREAD}\n", summary
  end

  def test_succeeds_and_warns_when_github_has_no_token
    @github = TokenlessGitHub.new(jobs: PASSED)

    assert_equal [0, "::warning::GitHub says no\n", []], [run_with(BRANCH), annotations, github.requests]
  end

  private

  def same_changelog_at_both_commits
    { ["CHANGELOG.md", SHA] => InvoiceChangelog::RELEASED,
      ["CHANGELOG.md", InvoiceRepository::RELEASED] => InvoiceChangelog::RELEASED }
  end
end
