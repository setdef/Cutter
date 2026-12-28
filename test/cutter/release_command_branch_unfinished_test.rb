# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"
require "support/later_commit"

class ReleaseCommandBranchUnfinishedTest < CommandTestCase
  UNRECORDED = LaterCommit.invoice(InvoiceChangelog::TAGGED)
  RECORDED = LaterCommit.invoice(InvoiceChangelog::RECORDED)
  NOTHING_LEFT = "commit=\nversion=\ntag=\npublished=false\nrecord=false\n"

  def test_goes_on_to_record_a_published_release_that_trunks_changelog_lacks
    @github = FakeGitHub.new(**UNRECORDED)

    assert_equal [0, "commit=\nversion=\ntag=\nrecord-tag=v0.4.0\nrecord-commit=#{SHA}\npublished=false\n" \
                     "record=true\n"], [run_with(LaterCommit::TRUNK), outputs]
  end

  def test_says_after_the_preview_that_it_records_the_release
    @github = FakeGitHub.new(**UNRECORDED)
    run_with(LaterCommit::TRUNK)

    assert_equal "Nothing to release: CHANGELOG.md at 5b0c1d2 lists nothing new since v0.4.0.\n" \
                 "GitHub has published v0.4.0 of #{SHA}, and trunk's changelog has no ## [0.4.0] heading yet, " \
                 "so Cutter records the release.\n", summary
  end

  def test_goes_on_to_nothing_when_trunks_changelog_records_the_release
    @github = FakeGitHub.new(**RECORDED)

    assert_equal [0, NOTHING_LEFT], [run_with(LaterCommit::TRUNK), outputs]
  end

  def test_goes_on_to_nothing_when_trunks_changelog_cant_be_read
    @github = FakeGitHub.new(**UNRECORDED, files: UNRECORDED.fetch(:files).except(["CHANGELOG.md", "trunk"]))

    assert_equal [0, NOTHING_LEFT], [run_with(LaterCommit::TRUNK), outputs]
  end

  def test_goes_on_to_nothing_when_no_release_comes_before_the_commit
    @github = FakeGitHub.new(**UNRECORDED, releases: [])
    run_with(LaterCommit::TRUNK)

    assert outputs.end_with?("\npublished=false\nrecord=false\n")
  end

  def test_publishes_nothing
    @github = FakeGitHub.new(**UNRECORDED)
    run_with(LaterCommit::TRUNK)

    assert_empty github.published
  end
end
