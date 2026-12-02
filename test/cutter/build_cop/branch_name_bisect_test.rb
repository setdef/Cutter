# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"
require "support/shown_branch"

class BuildCopBranchNameBisectTest < BisectTestCase
  include ShownBranch

  def test_shows_the_branch_of_a_bisection_that_waits_as_the_text_it_is
    tried(SECOND, ci_run(10, SECOND, nil))

    assert_includes decision.summary, "**#{SHOWN}**: CI run [2](#{PAGE}/2) failed, and the build cop bisects"
  end

  def test_shows_the_branch_of_a_batch_it_does_not_bisect_as_the_text_it_is
    hold(files: { THIRD.sha => [".github/workflows/ci.yml"] })

    assert_includes decision.summary, "a workflow file that #{SHOWN} doesn't, and GitHub refuses"
  end
end
