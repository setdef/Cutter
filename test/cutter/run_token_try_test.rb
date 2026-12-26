# frozen_string_literal: true

require "test_helper"
require "cutter/run_token_try"
require "support/fake_github"

class RunTokenTryTest < Minitest::Test
  LINE = "POST /repos/acme/invoice/git/refs"

  def test_finds_no_refusal_and_asks_nothing_of_the_workflow_files_when_github_takes_the_ref
    github = FakeGitHub.new(differing: true)

    refute(on(github).refused? { :taken })
    assert_empty github.requests
  end

  def test_finds_a_refusal_for_a_403_where_the_workflow_files_differ
    assert(on(FakeGitHub.new(differing: true)).refused? { raise Cutter::GitHub::Error.answered(LINE, 403) })
  end

  def test_raises_a_403_where_the_workflow_files_are_the_default_branchs
    error = Cutter::GitHub::Error.answered(LINE, 403)

    assert_same error, raised(error, FakeGitHub.new)
  end

  def test_raises_every_other_failure_whatever_the_workflow_files
    errors = [Cutter::GitHub::Error.answered(LINE, 422), Cutter::GitHub::Error.answered(LINE, 502),
              Cutter::GitHub::Limited.answered(LINE, 403), Cutter::GitHub::Unanswered.new("no answer")]

    assert_equal(errors, errors.map { raised(it, FakeGitHub.new(differing: true)) })
  end

  private

  def on(github) = @on = Cutter::RunTokenTry.new(github, "4" * 40)

  def raised(error, github) = assert_raises(Cutter::GitHub::Error) { on(github).refused? { raise error } }
end
