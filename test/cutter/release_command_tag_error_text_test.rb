# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"
require "cutter/github/error"

class ReleaseCommandTagErrorTextTest < CommandTestCase
  FAILED = "GitHub answered 500 to GET /repos/acme/invoice/actions/runs/7/jobs"
  WAITS = "The release of `v0.4.0` waits for the release job to run again"

  def setup
    error = Cutter::GitHub::Error.new(FAILED, status: 500)
    @github = FakeGitHub.new(**InvoiceRepository::HELD, jobs: PASSED, error:)
    run_with("CUTTER_ISSUES" => "true")
  end

  def test_says_in_the_issue_that_the_release_waits_for_the_release_job_to_run_again
    body = tracker.changes.first.body

    assert_equal([true, true], [WAITS, "No later run finishes it by itself"].map { body.include?(it) })
  end

  def test_says_in_the_issue_what_failed
    assert_includes tracker.changes.first.body, "#{FAILED}; run the release job again"
  end

  def test_still_says_what_failed_in_an_error_annotation_and_sets_no_release_output
    assert_equal ["::error::#{FAILED}; run the release job again\n", "published=false\nrecord=false\n"],
                 [annotations, outputs]
  end
end
