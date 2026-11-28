# frozen_string_literal: true

require "test_helper"
require "support/record_step_test_case"
require "support/tokenless_github"

class RecordStepStopTest < RecordStepTestCase
  # A FakeGitHub that answers every request for a file with a status of 500.
  class Unanswering < FakeGitHub
    def file(*) = raise(Cutter::GitHub::Error, "GitHub answered 500 to GET /repos/acme/invoice/contents/CHANGELOG.md")
  end

  def test_stops_when_the_record_command_fails_and_pushes_nothing
    @command = FakeCommand.new { "the record-command exited with 3" }

    assert_equal [1, [], "::error::the record-command exited with 3\n"], [record, pushed, out.string]
  end

  def test_stops_when_the_record_command_changes_a_workflow
    assert_stops_for_a_change_to(".github/workflows/ci.yml")
  end

  def test_stops_when_the_record_command_changes_the_workflows_folder_itself
    assert_stops_for_a_change_to(".github/workflows")
  end

  def test_stops_when_git_fails
    @command = FakeCommand.new { raise Cutter::GitFailure, "git fetch failed" }

    assert_equal [1, "git fetch failed\n"], [record, summary]
  end

  def test_stops_when_github_answers_an_error_and_says_a_rerun_helps
    @github = Unanswering.new(**InvoiceRepository::HELD)

    assert_equal [1, [], "GitHub answered 500 to GET /repos/acme/invoice/contents/CHANGELOG.md; run the release " \
                         "job again to record it\n"], [record, pushed, summary]
  end

  def test_stops_without_a_token_and_asks_nothing
    @github = TokenlessGitHub.new(**InvoiceRepository::HELD)

    assert_equal [1, [], 0, "the record step got no GitHub token on standard input\n"],
                 [record, github.requests, checkout.fetches, summary]
  end

  private

  def assert_stops_for_a_change_to(path)
    @command = FakeCommand.new { checkout.write(path, "") && nil }

    assert_equal [1, [], "the record-command changed #{path}, which the run's token can't push\n"],
                 [record, pushed, summary]
  end
end
