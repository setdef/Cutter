# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandRecordTest < CommandTestCase
  NOTHING_LEFT = [0, "GitHub has a release v0.4.0 already, and its record is finished, so this run has nothing " \
                     "left to do\n", "published=false\nrecord=false\n"].freeze

  def setup = @github = FakeGitHub.new(jobs: PASSED, **InvoiceRepository::UNRECORDED)

  def test_succeeds_for_a_published_release_that_trunk_does_not_record
    assert_equal 0, run_with
  end

  def test_publishes_nothing_for_a_published_release_that_trunk_does_not_record
    run_with

    assert_empty github.published
  end

  def test_deletes_no_draft_for_a_published_release
    run_with

    refute_includes github.requests, :discard_drafts
  end

  def test_sets_the_outputs_that_send_the_workflow_on_to_record
    run_with

    assert_equal "commit=#{SHA}\nversion=0.4.0\ntag=v0.4.0\npublished=false\nrecord=true\n", outputs
  end

  def test_says_in_the_summary_that_it_goes_on_to_record
    run_with

    assert_equal "GitHub has published v0.4.0 of #{SHA}, and trunk's changelog has no ## [0.4.0] heading yet, " \
                 "so Cutter records the release.\n", summary
  end

  def test_needs_no_artifact_to_record_a_published_release
    assert_equal 0, run_with("CUTTER_ARTIFACT_PATH" => "no-such-folder")
  end

  def test_has_nothing_to_do_when_trunk_records_the_release
    @github = FakeGitHub.new(jobs: PASSED, **InvoiceRepository::RECORDED)

    assert_equal NOTHING_LEFT, [run_with, summary, outputs]
  end

  def test_has_nothing_to_do_when_the_release_is_finished_though_a_job_of_the_run_failed
    @github = FakeGitHub.new(jobs: [Cutter::Job.new(1, "test", "failure")], **InvoiceRepository::RECORDED)

    assert_equal NOTHING_LEFT, [run_with, summary, outputs]
  end

  def test_stops_at_an_earlier_check_when_the_release_is_published
    @github = FakeGitHub.new(jobs: [Cutter::Job.new(1, "test", "failure")], **InvoiceRepository::UNRECORDED)

    assert_equal [1, "test did not pass in this run, so v0.4.0 is not released\n", "published=false\nrecord=false\n"],
                 [run_with, summary, outputs]
  end
end
