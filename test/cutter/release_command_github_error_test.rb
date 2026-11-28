# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"
require "cutter/github/error"

class ReleaseCommandGitHubErrorTest < CommandTestCase
  FAILED = "GitHub answered 500 to GET /repos/acme/invoice/actions/runs/7/jobs"

  def setup = fail_with(Cutter::GitHub::Error.new(FAILED))

  def test_fails_when_github_fails
    assert_equal 1, run_with
  end

  def test_says_what_failed_and_what_to_do_in_an_error_annotation
    run_with

    assert_equal "::error::#{FAILED}; run the release job again\n", out.string
  end

  def test_says_it_published_nothing
    run_with

    assert_equal "published=false\nrecord=false\n", outputs
  end

  def test_says_what_failed_in_the_summary
    run_with

    assert_equal "#{FAILED}; run the release job again\n", summary
  end

  def test_raises_an_error_of_any_other_kind
    fail_with(NoMethodError.new("a bug"))

    assert_raises(NoMethodError) { run_with }
  end

  private

  # Makes the run's jobs raise `error`.
  def fail_with(error) = @github = FakeGitHub.new(**InvoiceRepository::HELD, jobs: PASSED, error:)
end
