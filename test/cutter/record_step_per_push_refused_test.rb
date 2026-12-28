# frozen_string_literal: true

require "test_helper"
require "support/record_per_push_test_case"
require "support/refused_per_push"

class RecordStepPerPushRefusedTest < RecordPerPushTestCase
  def test_records_on_each_branch_starts_ci_and_succeeds
    refuse(422)

    assert_equal [0, 1, [["ci.yml", BRANCH], ["ci.yml", "trunk"]]], [record, trunk.pushed.size, starts]
  end

  def test_warns_and_files_an_issue_for_each_branch
    refuse(422)
    record

    assert_includes out.string, "::warning::per-push.yml did not start on trunk: GitHub answered 422 to POST"
    assert_equal [BRANCH, "trunk"].map { "Cutter can't start the per-push workflow on `#{it}`" }, filed_titles
  end

  def test_files_nothing_when_github_fails_the_start
    refuse(503)

    assert_equal [0, []], [record, filed_titles]
  end

  private

  def refuse(status) = @github = RefusedPerPush.answer(FakeGitHub, status, **HELD)
end
