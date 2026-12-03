# frozen_string_literal: true

require "test_helper"
require "support/billing_repository"
require "support/later_commit"
require "support/untagged_test_case"

class ReleaseCommandUntaggedHoldTest < UntaggedTestCase
  LATER = "5b0c1d2#{'0' * 33}".freeze

  def test_says_how_to_add_the_version_workflow_when_the_run_has_no_record
    status = run_untagged(record: nil)

    assert_equal [0, [], []], [status, github.created, github.published]
    assert_equal "::notice::4f2a9c1 would release as v0.4.0, but this run has no record from Cutter's version " \
                 "workflow, so its build may carry another version, and Cutter releases nothing: add a job that " \
                 "calls setdef/Cutter/.github/workflows/version.yml, build with its version output, and put the " \
                 "job in the needs of your build jobs and your release job\n", out.string
  end

  def test_releases_nothing_when_the_version_workflow_ran_another_commit_of_cutter
    run_untagged(record: { cutter: "1234567#{'0' * 33}" })

    assert_released_nothing_and_warns("the version workflow ran Cutter at 1234567, and the release workflow at " \
                                      "c0ffee0, so Cutter releases nothing: pin both at one commit")
  end

  def test_releases_nothing_when_the_version_workflow_read_another_changelog
    run_untagged(record: { changelog: "docs/CHANGELOG.md" })

    assert_released_nothing_and_warns("the version workflow's changelog input differs from the release " \
                                      "workflow's, so Cutter releases nothing: give both the same changelog input")
  end

  def test_releases_nothing_when_the_version_workflow_read_other_packages
    run_untagged(record: { packages: "invoice/ gems/invoice/CHANGELOG.md" })

    assert_released_nothing_and_warns("the version workflow's packages input differs from the release " \
                                      "workflow's, so Cutter releases nothing: give both the same packages input")
  end

  def test_says_nothing_of_a_release_for_a_commit_that_releases_nothing
    held(**LaterCommit.invoice(InvoiceChangelog::TAGGED))
    run_untagged(LaterCommit::TRUNK)

    assert_equal [[], [], ""], [github.created, github.published, out.string]
  end

  def test_releases_no_package_of_several_from_a_run_for_trunk
    @github = FakeGitHub.new(**BillingRepository::HELD, jobs: PASSED)
    run_untagged({ "CUTTER_PACKAGES" => BillingRepository::PACKAGES })

    assert_equal [[], []], [github.created, github.published]
  end

  def test_releases_nothing_when_the_build_carries_another_version
    run_untagged(record: { tags: [] })

    assert_released_nothing_and_warns("the version workflow told this run's build no version, and 4f2a9c1 would " \
                                      "release as v0.4.0, so Cutter releases nothing: a later commit's run " \
                                      "releases it")
  end

  def test_releases_nothing_when_the_record_is_no_json
    run_untagged(record: "{")

    assert_released_nothing_and_warns("the version workflow's record in this run is no JSON, so Cutter releases " \
                                      "nothing")
  end

  def test_releases_nothing_when_a_tag_is_on_a_later_commit
    held(trunk: [*HELD.fetch(:trunk), LATER], tags: HELD.fetch(:tags).merge("v0.4.1" => LATER))
    run_untagged

    assert_equal [[], []], [github.created, github.published]
    assert_includes out.string, "::notice::v0.4.1 is on 5b0c1d2, which comes after 4f2a9c1, so Cutter releases " \
                                "nothing from 4f2a9c1: no release comes after a newer one\n"
  end

  def test_leaves_the_commit_to_the_run_for_another_tag_on_it
    held(tags: HELD.fetch(:tags).merge("v1.0.0" => SHA))
    run_untagged

    assert_equal [[], []], [github.created, github.published]
    assert_includes out.string, "::notice::v1.0.0 points at 4f2a9c1 already, so the run for that tag releases it\n"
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

  def test_tags_nothing_where_the_workflow_files_differ_from_the_default_branchs
    held(differing: true)
    run_untagged

    assert_equal [[], []], [github.created, github.published]
    assert_includes out.string, "::notice::the workflow files at 4f2a9c1 differ from those on the default branch, " \
                                "and GitHub refuses the run's token a tag at such a commit, so Cutter releases " \
                                "nothing from 4f2a9c1: a later commit's run releases its changes, or give the release workflow a " \
                                "GitHub App with the app-id input and the app-private-key secret\n"
  end

  def test_tags_the_commit_with_the_apps_token_where_the_workflow_files_differ
    held(differing: true, app: true)
    run_untagged

    assert_equal [[FakeGitHub::Created.new("v0.4.0", SHA, "v0.4.0", :app)], ["v0.4.0"]],
                 [github.created, github.published.map(&:tag)]
  end

  def test_mints_nothing_where_the_workflow_files_are_the_default_branchs
    held(app: true)
    run_untagged

    assert_equal [:run], github.created.map(&:token)
    refute_includes github.requests, :minted
  end

  def test_releases_nothing_and_warns_for_an_app_with_a_problem_where_it_needs_one
    held(differing: true, app: "the app-id input is set, but the release step got no app-private-key secret")
    run_untagged

    assert_released_nothing_and_warns("the app-id input is set, but the release step got no app-private-key secret")
  end

  def test_goes_on_to_record_a_release_it_published_before
    held(**InvoiceRepository::UNRECORDED)
    run_untagged

    assert_equal [[], "record-tag=v0.4.0\nrecord-commit=#{SHA}\npublished=false\nrecord=true\n"],
                 [github.published, outputs.lines.drop(3).join]
  end

  def test_has_nothing_to_do_for_a_release_it_published_and_recorded
    recorded = InvoiceRepository::RECORDED
    trunk = "#{InvoiceChangelog::RECORDED}\n## [0.3.2] - 2026-11-01\n"
    held(**recorded, files: recorded.fetch(:files).merge(["CHANGELOG.md", "trunk"] => trunk))
    status = run_untagged

    assert_equal [0, [], "published=false\nrecord=false\n"], [status, github.published, outputs.lines.drop(3).join]
    assert_includes summary, "GitHub has published v0.4.0 of #{SHA}, and its record is finished.\n"
  end

  private

  def assert_released_nothing_and_warns(message)
    assert_equal [[], [], "::warning::#{message}\n"], [github.created, github.published, out.string]
    assert_includes summary, "#{message}\n"
  end
end
