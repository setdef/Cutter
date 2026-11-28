# frozen_string_literal: true

require "test_helper"
require "support/command_test_case"

class ReleaseCommandDraftTest < CommandTestCase
  def setup = @github = FakeGitHub.new(**InvoiceRepository::HELD, jobs: PASSED, drafts: { "v0.4.0" => [5] })

  def test_goes_on_to_release_the_tag
    assert_equal 0, run_with
  end

  def test_publishes_the_release_after_it_deletes_the_draft
    run_with

    order = github.requests.last(2).map { it.is_a?(Symbol) ? it : :published }

    assert_equal %i[discard_drafts published], order
  end

  def test_says_on_standard_error_that_it_deleted_the_draft_and_its_id
    run_with

    assert_equal "Cutter: deleted the draft release 5 of v0.4.0, which an earlier run left\n", err.string
  end

  def test_deletes_no_draft_when_a_check_stops_the_release
    run_with("GITHUB_REF_NAME" => "v0.4")

    refute_includes github.requests, :discard_drafts
  end
end
