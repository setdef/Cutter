# frozen_string_literal: true

require "test_helper"
require "cutter/github/error"
require "support/desk_test_case"

class IssuesDeskAdviceTest < DeskTestCase
  ADVICE = "; grant issues: write to the job that calls this workflow, and turn issues on in the repository's settings"
  UNTOLD = "; Cutter can't file an issue for what this run left undone, so the run fails"

  def self.answered(status)
    Cutter::GitHub::Error.new("GitHub answered #{status} to POST /repos/acme/invoice/issues", status:)
  end

  def test_gives_the_advice_for_each_answer_that_says_the_token_or_the_repository_refuses_issues
    [401, 403, 404, 410].map { self.class.answered(it) }.each do |error|
      assert_equal "::error::#{error}#{UNTOLD}#{ADVICE}\n", said_to_file(error)
    end
  end

  def test_gives_no_advice_for_an_answer_of_another_status_or_none
    timeout = Cutter::GitHub::Unanswered.new("POST /issues failed with Net::ReadTimeout")

    [422, 502].map { self.class.answered(it) }.push(timeout).each do |error|
      assert_equal "::error::#{error}#{UNTOLD}\n", said_to_file(error)
    end
  end

  def test_gives_no_advice_for_a_rate_limit_that_github_answers_as_forbidden
    limit = Cutter::GitHub::Limited.answered("POST /repos/acme/invoice/issues", 403)

    assert_equal "::error::#{limit}#{UNTOLD}\n", said_to_file(limit)
  end

  def test_gives_no_advice_when_an_outage_leaves_it_unable_to_read_its_issues_to_close_any
    outage = self.class.answered(503)
    tracker = FakeTracker.new([open_for(12, TRUNK)], failing: { open_issues: outage })

    status = settle(tracker, [], ["build-cop trunk"])

    assert_equal [0, "::warning::#{outage}; Cutter can't read its issues to close any\n"], [status, out.string]
  end

  private

  def said_to_file(error)
    out.truncate(0)
    out.rewind
    settle(FakeTracker.new(failing: { file: error }), [TRUNK])
    out.string.dup
  end
end
