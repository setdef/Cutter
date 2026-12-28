# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandTest < ReleaseCommandTestCase
  def test_tags_the_commit_that_prepare_made_and_publishes_its_release
    assert_equal 0, release
    assert_equal [[["v0.4.0", PREPARED]], [["v0.4.0", "invoice 0.4.0"]]],
                 [created, github.published.map { [it.tag, it.title] }]
  end

  def test_takes_the_notes_from_the_dated_section
    release

    assert_equal InvoiceChangelog::RECORDED.lines.drop(4).join, github.published.fetch(0).page.notes
  end

  def test_publishes_the_files_that_the_run_built
    release

    assert_equal %w[SHA256SUMS invoice-0.4.0.gem], github.published.fetch(0).assets.keys.sort
  end

  def test_tells_later_jobs_what_it_released
    release

    assert_equal ["true", PREPARED, "0.4.0", "v0.4.0",
                  JSON.generate({ "" => { tag: "v0.4.0", version: "0.4.0", commit: PREPARED } })],
                 outputs.values_at("published", "commit", "version", "tag", "releases")
  end

  def test_releases_nothing_when_prepare_made_no_commit
    assert_equal 0, release({}, note: nil)
    assert_nothing_out("Nothing to release")
  end

  def test_releases_nothing_when_another_job_failed
    held(jobs: [Cutter::Job.new(1, "test", "failure"), PASSED.last])

    assert_equal 0, release
    assert_nothing_out("test did not pass in this run, so v0.4.0 is not released")
  end

  def test_releases_nothing_once_somebody_reverts_cutters_commit
    held(trunk: [RELEASED, PREPARED, LATER], messages: { LATER => "revert: x\n\nThis reverts commit #{PREPARED}." })

    assert_equal 0, release
    assert_nothing_out("d00d1e5 reverts Cutter's commit")
  end

  def test_fails_when_the_run_built_no_files
    # A build that makes nothing is the commit's fault, which the build cop
    # settles.
    assert_equal 1, release({ "CUTTER_ARTIFACT_PATH" => "/nowhere" })
    assert_nothing_out("this run uploaded no artifact named release")
  end

  def test_goes_on_from_the_tag_that_an_earlier_try_made
    held(tags: { "v0.3.2" => RELEASED, "v0.4.0" => PREPARED })
    release

    assert_equal [[], ["v0.4.0"]], [created, github.published.map(&:tag)]
  end

  def test_deletes_the_draft_that_an_earlier_try_left
    held(drafts: { "v0.4.0" => [41] })
    release
    requests = github.requests

    assert_operator requests.index(:discard_drafts), :<, requests.index(github.published.first)
  end

  def test_publishes_nothing_twice
    held(tags: { "v0.3.2" => RELEASED, "v0.4.0" => PREPARED }, releases: %w[v0.3.2 v0.4.0])
    release

    assert_equal [[], [], "true"], [created, github.published, outputs.fetch("published")]
  end
end
