# frozen_string_literal: true

require "test_helper"
require "support/release_test_case"
require "support/tokenless_github"

class ReleaseChecksTest < ReleaseTestCase
  def test_passes_a_tag_whose_every_check_passes
    assert_nil problem
  end

  def test_stops_when_github_has_a_problem_of_its_own_before_it_checks_anything_else
    @github = TokenlessGitHub.new(jobs: PASSED)

    assert_equal ["GitHub says no", []], [problem("v0.4"), github.requests]
  end

  def test_stops_a_malformed_tag
    assert_equal "v0.4 is not v plus a version such as v0.4.0", problem("v0.4")
  end

  def test_asks_github_nothing_about_a_malformed_tag
    problem("v0.4")

    assert_empty github.requests
  end

  def test_stops_a_lightweight_tag
    github_with(jobs: PASSED, lightweight_tags: ["v0.4.0"])

    assert_equal "v0.4.0 is a lightweight tag; push an annotated tag (git tag -a)", problem
  end

  def test_stops_when_a_job_did_not_pass
    github_with(jobs: [Cutter::Job.new(1, "test", "failure")])

    assert_equal "test did not pass in this run, so v0.4.0 is not released", problem
  end

  def test_stops_when_github_has_the_release_and_trunk_records_it
    github_with(jobs: PASSED, **InvoiceRepository::RECORDED)

    assert_equal "GitHub has a release v0.4.0 already", problem
  end

  def test_stops_when_the_artifact_is_empty
    empty_artifact

    assert_equal "this run uploaded no artifact named release", problem
  end

  def test_stops_when_the_artifact_was_uploaded_but_not_downloaded
    github_with(jobs: PASSED, artifacts: ["release"])
    empty_artifact

    assert_equal "the artifact release could not be downloaded from this run; run the release job again", problem
  end

  def test_checks_that_no_recorded_release_exists_before_it_checks_the_artifact
    github_with(jobs: PASSED, **InvoiceRepository::RECORDED)
    empty_artifact

    assert_equal "GitHub has a release v0.4.0 already", problem
  end

  def test_asks_in_the_order_of_the_steps_and_stops_at_the_first_that_fails
    github_with(jobs: [Cutter::Job.new(1, "test", "failure")])
    problem

    assert_equal %i[annotated_tag? tag_commit on_branch? jobs], github.requests
  end
end
