# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"

class TakenBackTest < BuildCopTestCase
  # Run 2, for the commit BROKE, made Cutter's commit for v0.4.0, and failed
  # twice.
  MADE = commit("made", "chore: release v0.4.0\n\n#{PAGE}/2 made this commit.\n")

  def test_reverts_cutters_commit_before_it_blames_any_other
    hold(trunk: [PASSED, BROKE, MADE])

    assert_equal ["revert", MADE.sha, "2"], outputs
  end

  def test_says_that_no_other_commit_is_blamed_yet
    hold(trunk: [PASSED, BROKE, MADE])

    assert_includes decision.summary, "takes back its commit for v0.4.0"
  end

  def test_leaves_it_to_a_person_when_the_revert_conflicts
    @clones = FakeClones.new(conflicts: ["VERSION"])
    hold(trunk: [PASSED, BROKE, MADE])

    assert_equal ["report", true], [decision.action, decision.stops?]
    assert_includes decision.summary, "for v0.4.0 has to go, and its revert conflicts in VERSION: revert it yourself"
  end

  def test_leaves_the_commit_of_a_version_that_is_out
    out = MADE.sha
    hold(trunk: [PASSED, BROKE, MADE], tags: { "v0.4.0" => out })

    refute_equal out, decision.commit
  end

  def test_leaves_the_commit_that_another_run_made_and_still_tests
    other = commit("other", "chore: release v0.4.0\n\n#{PAGE}/9 made this commit.\n")
    hold(trunk: [PASSED, BROKE, other])

    refute_equal other.sha, decision.commit
  end
end
