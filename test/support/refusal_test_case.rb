# frozen_string_literal: true

require "support/build_cop_test_case"

class RefusalTestCase < BuildCopTestCase
  private

  def assert_reverted(culprit)
    hold(trunk: [PASSED, culprit], runs: [again(2, culprit, "failure"), RUNS.last])

    assert_equal ["revert", culprit.sha], [decision.action, decision.commit]
  end

  def assert_reported(culprit, reason)
    hold(trunk: [PASSED, culprit], runs: [again(2, culprit, "failure"), RUNS.last])

    assert_equal [["report", culprit.sha, "2"], [], "**trunk**: CI run [2](#{PAGE}/2) failed. #{culprit.short} is " \
                                                    "the only commit it tested since the last passing run, and the " \
                                                    "build cop doesn't revert it: #{reason}. trunk stays red until " \
                                                    "a person fixes it."],
                 [outputs, clones.events, decision.summary]
  end
end
