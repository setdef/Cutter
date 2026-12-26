# frozen_string_literal: true

require "test_helper"
require "support/skipped_test_case"

class BuildCopSkippedTest < SkippedTestCase
  def test_bisects_the_commits_since_the_job_last_passed
    branch = BRANCHES.fetch(SECOND)

    assert_equal [["bisect", "", "2"],
                  [FakeCI::Created.new(branch, SECOND.sha), FakeCI::Started.new("ci.yml", branch)]], [outputs, taken]
  end

  def test_says_which_commits_it_bisects
    assert_match(/It tested 4 commits since test last passed, from #{FIRST.short} to #{BROKE.short}, and one of them/,
                 decision.summary)
  end

  def test_reverts_the_commit_that_broke_the_job
    failing(SECOND)
    passing(FIRST)

    assert_equal ["revert", SECOND.sha, "2"], outputs
  end

  def test_says_how_it_found_the_commit
    failing(SECOND)
    passing(FIRST)

    assert_includes decision.summary, "bisecting the 4 commits it tested since test last passed found that " \
                                      "#{SECOND.short} is the first that fails test"
  end
end
