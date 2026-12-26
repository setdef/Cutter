# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"
require "cutter/github/error"

class BuildCopBisectBesideTest < BisectTestCase
  def test_runs_the_commit_that_fails_again_while_it_tries_its_parent
    failing(SECOND)
    failing(FIRST)

    branch = BRANCHES.fetch(PARENT)

    assert_equal [FakeCI::Created.new(branch, PARENT.sha), FakeCI::Started.new("ci.yml", branch),
                  FakeCI::Rerun.new(11)], taken
  end

  def test_runs_the_commit_after_the_middle_again_when_the_middle_decides
    failing(SECOND)

    assert_equal FakeCI::Rerun.new(10), taken.last
  end

  def test_says_what_it_runs_again
    failing(SECOND)

    assert_includes decision.summary, "by the jobs that failed: test. At the same time, it runs the failed jobs of " \
                                      "CI run [10](#{PAGE}/10) again, at the commit after it."
  end

  def test_runs_nothing_again_when_the_try_didnt_start
    failing(SECOND)
    github.define_singleton_method(:start_workflow) { |*| raise Cutter::GitHub::Error, "GitHub answered 502" }

    assert_empty taken.grep(FakeCI::Rerun)
  end

  def test_runs_nothing_again_while_more_commits_are_left
    assert_empty taken.grep(FakeCI::Rerun)
  end
end
