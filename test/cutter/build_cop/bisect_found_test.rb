# frozen_string_literal: true

require "test_helper"
require "support/bisect_test_case"

class BuildCopBisectFoundTest < BisectTestCase
  def test_reverts_the_first_commit_that_fails
    passing(SECOND)
    failing(THIRD)

    assert_equal ["revert", THIRD.sha, "2"], outputs
  end

  def test_says_bisecting_found_it
    passing(SECOND)
    failing(THIRD)

    assert_equal "**trunk**: CI run [2](#{PAGE}/2) failed. It failed again, and bisecting the 4 commits it tested " \
                 "since the last passing run found that #{THIRD.short} is the first that fails test, so the build " \
                 "cop reverts it, pushes the revert to trunk, and starts CI there.", decision.summary
  end

  def test_tries_the_last_commit_when_every_commit_before_it_passes
    passing(SECOND)
    passing(THIRD)

    assert_tries(BROKE)
  end

  def test_reverts_the_last_commit_when_it_fails_and_every_commit_before_it_passes
    passing(SECOND)
    passing(THIRD)
    failing(BROKE)

    assert_equal ["revert", BROKE.sha, "2"], outputs
  end

  def test_reverts_the_first_commit_when_its_parent_passes
    failing(SECOND)
    failing(FIRST)
    passing(PARENT)

    assert_equal ["revert", FIRST.sha], [decision.action, decision.commit]
  end
end
