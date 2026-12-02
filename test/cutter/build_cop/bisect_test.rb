# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectTest < BisectTestCase
  def test_tries_the_commit_in_the_middle_first
    assert_equal ["bisect", "", "2", false], [*outputs, decision.stops?]
  end

  def test_says_which_commit_it_tries_and_how_it_judges_it
    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. It tested 4 commits since the last passing run, from " \
                 "#{FIRST.short} to #{BROKE.short}, and one of them broke trunk. To find it, the build cop pushes " \
                 "`#{BRANCHES.fetch(SECOND)}` and starts CI there, to judge #{SECOND.short} by the jobs that failed: " \
                 "test.", decision.summary
  end

  def test_waits_for_the_run_on_the_branch
    tried(SECOND, ci_run(10, SECOND, nil))

    assert_equal ["none", "**trunk**: CI run [2](#{PAGE}/2) failed, and the build cop bisects the 4 commits it " \
                          "tested: it waits for CI run [10](#{PAGE}/10), on `#{BRANCHES.fetch(SECOND)}`, which " \
                          "tests #{SECOND.short}."], [decision.action, decision.summary]
  end

  def test_asks_for_the_branches_once
    failing(SECOND)
    decision

    assert_equal 1, github.requests.count(:bisect_branches)
  end
end
