# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"
require "cutter/build_cop/idle"

class BuildCopRetrialPairTest < RetrialTestCase
  def initialize(name)
    super
    failed_once
    never_tried
  end

  def test_tries_the_commit_before_while_it_runs_the_failed_jobs_again
    assert_equal [*STARTED, FakeCI::Rerun.new(2)], taken
  end

  def test_says_it_tries_the_commit_before_too
    assert_equal [["rerun", "", "2"],
                  "**trunk**: CI run [2](#{PAGE}/2) failed. A failed job could be flaky, so the build cop runs its " \
                  "failed jobs again: test. At the same time, to tell whether the failure began outside the " \
                  "repository, it tries the commit before, #{PASSED.short}: it pushes `#{BRANCH}` and starts the " \
                  "workflow there."], [outputs, decision.summary]
  end

  def test_changes_nothing_without_revert
    assert_equal [nil, []], [decision.take(Cutter::BuildCop::Idle.new), github.changes]
  end

  def test_tries_the_commit_before_once
    before([1, nil])

    assert_equal [FakeCI::Rerun.new(2)], taken
  end

  def test_tries_nothing_for_jobs_that_never_failed
    hold(jobs: { 2 => [Cutter::BuildCop::RedJob.new("test", :canceled)] })

    assert_equal [FakeCI::Rerun.new(2)], taken
  end
end
