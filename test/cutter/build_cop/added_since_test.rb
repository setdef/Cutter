# frozen_string_literal: true

require "test_helper"
require "support/skipped_test_case"

class BuildCopAddedSinceTest < SkippedTestCase
  # PASSED's run has no `test`, which a later commit added. GitHub skipped it on
  # THIRD, whose run passed.

  def initialize(name)
    super
    hold_passed(1 => ["lint"])
    hold(lacking: { 1 => ["test"] })
  end

  def test_bisects_the_commits_since_the_last_run_without_the_job
    assert_match(/It tested 4 commits since the last run without test, from #{FIRST.short} to #{BROKE.short}/,
                 decision.summary)
  end

  def test_reports_a_run_of_the_commit_whose_run_had_no_such_job
    hold(runs: [again(2, PASSED, "failure"), *held.fetch(:runs).drop(1)])

    assert_includes decision.summary, "It tested no commit since CI run [1](#{PAGE}/1), in which there was no test."
  end
end
