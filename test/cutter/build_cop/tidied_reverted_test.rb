# frozen_string_literal: true

require "test_helper"
require "support/retrial_test_case"
require "cutter/github/error"

class BuildCopTidiedRevertedTest < RetrialTestCase
  REVERT = commit("revert", "revert: feat: writes CSV\n\nThis reverts commit #{BROKE.sha}.\n")

  def initialize(name)
    super
    hold(trunk: [PASSED, BROKE, REVERT], runs: [ci_run(3, REVERT, nil), *RUNS], branches: [BRANCH])
    before([1, nil])
  end

  def test_stops_the_try_once_the_branch_holds_a_revert
    assert_equal [FakeCI::Canceled.new(TRY), FakeCI::Deleted.new(BRANCH)], taken
  end

  def test_warns_when_github_fails_to_stop_it
    github.define_singleton_method(:cancel_run) { |_| raise Cutter::GitHub::Error, "GitHub answered 409" }

    assert_equal "GitHub answered 409; the build cop's next run stops the tries it no longer needs",
                 decision.take(live).to_s
  end
end
