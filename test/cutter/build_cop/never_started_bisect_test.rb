# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopNeverStartedBisectTest < BisectTestCase
  def test_bisects_the_commits_of_a_run_that_never_started
    hold_never_started

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) never started. It tested 4 commits since the last passing " \
                 "run, from #{FIRST.short} to #{BROKE.short}, and one of them broke trunk. To find it, the build " \
                 "cop pushes `bisect/#{SECOND.sha}` and starts CI there, to judge #{SECOND.short} by whether CI " \
                 "starts there.", decision.summary
  end

  def test_says_it_while_it_waits_for_a_trial
    hold_never_started
    tried(SECOND, ci_run(10, SECOND, nil))

    assert_includes decision.summary, "never started, and the build cop bisects the 4 commits it tested: it waits for "
  end
end
