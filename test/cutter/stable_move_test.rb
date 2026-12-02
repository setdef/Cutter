# frozen_string_literal: true

require "test_helper"
require "support/stable_move_test_case"

class StableMoveTest < StableMoveTestCase
  def test_moves_stable_to_the_highest_release_with_the_runs_token
    assert_equal [0, [FakeStable::Moved.new("stable", TAGGED, RELEASED, :run)]], [move(stable: RELEASED), moved]
  end

  def test_says_where_it_moved_stable_from_and_to
    move(stable: RELEASED)

    assert_equal "Moved stable from 1a0b0c0 to 4f2a9c1, the commit of v1.1.0.\n", summary
  end

  def test_creates_stable_at_the_first_stable_release
    assert_equal [0, [FakeStable::Moved.new("stable", TAGGED, nil, :run)]], [move, moved]
  end

  def test_says_it_created_stable
    move

    assert_equal "Created stable at 4f2a9c1, the commit of v1.1.0.\n", summary
  end

  def test_leaves_stable_that_points_at_the_commit_already
    assert_equal [0, [], "stable points at 4f2a9c1, the commit of v1.1.0, already.\n"],
                 [move(stable: TAGGED), moved, summary]
  end

  def test_asks_nothing_of_the_workflow_files_when_stable_points_at_the_commit
    move(stable: TAGGED)

    refute_includes github.requests, :workflows_differ?
  end

  def test_moves_nothing_and_says_nothing_for_a_release_that_is_not_the_highest
    assert_equal [0, [], ""], [move(releases: %w[v1.0.0 v1.1.0 v1.2.0], tags: { "v1.2.0" => RELEASED }), moved, summary]
  end

  def test_moves_nothing_and_says_nothing_for_a_0_x_y_release
    held = { tags: { "v0.4.0" => TAGGED }, releases: %w[v0.4.0] }

    assert_equal [0, [], "", []], [move("v0.4.0", **held), moved, summary, github.requests]
  end
end
