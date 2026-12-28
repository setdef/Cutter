# frozen_string_literal: true

require "test_helper"
require "support/billing_repository"
require "support/later_commit"
require "support/untagged_test_case"

class ReleaseCommandUntaggedHoldTest < UntaggedTestCase
  LATER = "5b0c1d2#{'0' * 33}".freeze

  def test_releases_nothing_when_a_tag_is_on_a_later_commit
    held(trunk: [*HELD.fetch(:trunk), LATER], tags: HELD.fetch(:tags).merge("v0.4.1" => LATER))
    run_untagged

    assert_released_nothing_and_notes("v0.4.1 is on 5b0c1d2, which comes after 4f2a9c1, so Cutter doesn't " \
                                      "release v0.4.0 from 4f2a9c1: no release comes after a newer one")
  end

  def test_leaves_the_commit_to_the_run_for_another_tag_on_it_or_to_a_later_commit
    held(tags: HELD.fetch(:tags).merge("v0.5.0" => SHA))
    run_untagged

    assert_released_nothing_and_notes("v0.5.0 points at 4f2a9c1 already, so the run for that tag releases it, " \
                                      "unless that run stops, and then a later commit's run releases 4f2a9c1's " \
                                      "changes")
  end

  def test_leaves_the_commit_to_the_run_for_its_1_0_0_tag_and_holds_later_commits_for_it
    held(tags: HELD.fetch(:tags).merge("v1.0.0" => SHA))
    run_untagged

    assert_released_nothing_and_notes("v1.0.0 points at 4f2a9c1 already, so the run for that tag releases it, " \
                                      "and until GitHub publishes that release, Cutter releases no later commit")
    assert_match(/\A4f2a9c1 would release as v1\.0\.0: /, summary)
  end

  def test_tags_nothing_when_another_job_of_the_run_failed
    held(jobs: [Cutter::Job.new(1, "test", "failure"), PASSED.last])
    run_untagged

    assert_released_nothing_and_warns("test did not pass in this run, so v0.4.0 is not released")
  end

  def test_tags_nothing_when_the_run_uploaded_no_artifact
    run_untagged({ "CUTTER_ARTIFACT" => "dist", "CUTTER_ARTIFACT_PATH" => File::NULL })

    assert_released_nothing_and_warns("this run uploaded no artifact named dist")
  end

  def test_says_nothing_of_a_release_for_a_commit_that_releases_nothing
    held(**LaterCommit.invoice(InvoiceChangelog::TAGGED))
    run_untagged(LaterCommit::TRUNK)

    assert_equal [[], [], ""], [github.created, github.published, annotations]
  end

  def test_says_nothing_of_packages_that_release_nothing
    empty = "## [Unreleased]\n"
    files = { [BillingRepository::INVOICE, SHA] => empty, [BillingRepository::RECEIPT, SHA] => empty }
    @github = FakeGitHub.new(**BillingRepository::HELD, files:, jobs: PASSED)
    run_untagged({ "CUTTER_PACKAGES" => BillingRepository::PACKAGES })

    assert_equal "", annotations
  end
end
