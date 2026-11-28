# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"

# A release that GitHub has published, and that trunk's changelog doesn't
# record yet, which a run for its tag goes on to record.
class ReleaseUnrecordedTest < ReleaseTestCase
  def setup = github_with(jobs: PASSED, **InvoiceRepository::UNRECORDED)

  def test_stops_at_no_check_when_trunk_does_not_record_the_published_release
    assert_nil problem
  end

  def test_checks_no_artifact_of_a_release_published_already
    empty_artifact

    assert_nil problem
  end

  def test_is_published_when_github_has_a_release_of_the_tag
    assert_predicate self, :published?
  end

  def test_stops_at_a_job_that_did_not_pass_though_the_release_is_published
    github_with(jobs: [Cutter::Job.new(1, "test", "failure")], **InvoiceRepository::UNRECORDED)

    assert_equal "test did not pass in this run, so v0.4.0 is not released", problem
  end

  def test_stops_at_a_lightweight_tag_though_the_release_is_published
    github_with(jobs: PASSED, lightweight_tags: ["v0.4.0"], **InvoiceRepository::UNRECORDED)

    assert_equal "v0.4.0 is a lightweight tag; push an annotated tag (git tag -a)", problem
  end

  def test_stops_at_the_version_the_changelog_calls_for_though_the_release_is_published
    assert_equal "CHANGELOG.md at 4f2a9c1 calls for 0.4.0, not 0.3.3", problem("v0.3.3")
  end

  def test_asks_for_trunks_changelog_only_after_every_earlier_check_passed
    github_with(jobs: [Cutter::Job.new(1, "test", "failure")], **InvoiceRepository::UNRECORDED)
    problem

    assert_equal %i[annotated_tag? tag_commit on_branch? jobs], github.requests
  end
end
