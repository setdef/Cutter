# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/later"
require "cutter/build_cop/refused"
require "support/build_cop_issues_test_case"

class BuildCopCommandIssuesProblemTest < BuildCopIssuesTestCase
  REFUSED = "GitHub refused the push to trunk: [remote rejected] (protected branch hook declined)"
  MOVED = "trunk moved while the build cop reverted a commit on it; its next run decides again"

  def test_files_an_issue_for_a_push_github_refused_and_succeeds
    @clones = FakeClones.new(problem: Cutter::BuildCop::Refused.new(REFUSED))

    assert_equal [0, true], [command(ISSUES), body.include?("```text\n#{REFUSED}\n```")]
  end

  def test_files_an_issue_for_a_lost_race_and_still_warns
    @clones = FakeClones.new(problem: Cutter::BuildCop::Later::Raced.new(MOVED))

    assert_equal [0, ["The build cop can't put `trunk` right"], "::warning::#{MOVED}\n"],
                 [command(ISSUES), filed.map(&:title), out.string]
  end
end
