# frozen_string_literal: true

require "test_helper"
require "support/per_push_test_case"

class BuildCopPerPushGreenTest < PerPushTestCase
  def test_says_the_per_push_workflow_is_green_when_its_newest_run_passed
    pushes(ci_run(13, BROKE, "success"), again(12, BROKE, "failure"))

    assert_equal ["none", "**trunk**: the per-push workflow is green: per-push run [13](#{PAGE}/13) passed on " \
                          "#{BROKE.short}, so there is nothing to do."], [decision.action, decision.summary]
  end

  def test_shows_a_branchs_name_as_the_text_it_is
    branch = Cutter::BuildCop::PerPushBranch.new("fix_*csv*", [ci_run(13, BROKE, nil)], trials, BuildCopClock::WAIT)

    assert_equal "**fix\\_\\*csv\\***: no per-push run on fix\\_\\*csv\\* passed or failed among the runs the build " \
                 "cop read.", branch.decision(github, clones).summary
  end

  def test_says_so_when_no_per_push_run_passed_or_failed
    pushes(ci_run(13, BROKE, nil))

    assert_equal "**trunk**: no per-push run on trunk passed or failed among the runs the build cop read.",
                 decision.summary
  end
end
