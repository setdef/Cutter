# frozen_string_literal: true

require "test_helper"
require "support/stable_move_test_case"

class StableForeignTest < StableMoveTestCase
  ELSEWHERE = "e" * 40
  LEFT = "stable is at eeeeeee, which no tag of the project is on, so Cutter leaves it alone: give another name as " \
         "stable in .config/cutter.yml, or, if stable is Cutter's to move, move it to v1.1.0 or delete it"

  def test_leaves_a_branch_that_no_tag_is_on_and_says_both_ways_out
    assert_equal [0, [], "#{LEFT}\n", "::warning::#{LEFT}\n"],
                 [move(stable: ELSEWHERE), moved, summary, annotations]
  end

  def test_leaves_the_branch_with_an_app_too
    move(stable: ELSEWHERE, app: true)

    assert_empty moved
  end

  def test_moves_a_branch_at_a_tag_that_github_has_no_release_of
    move(stable: ELSEWHERE, tags: { "v1.0.1" => ELSEWHERE, "v1.1.0" => TAGGED })

    assert_equal 1, moved.size
  end

  def test_says_in_the_issue_to_give_another_name_or_to_move_or_delete_the_branch
    body = Cutter::StableConcerns.foreign("pro@duction", LEFT).body("run")

    assert_includes body, "If `pro@duction` is for something else, give another name as `stable` in"
    assert_includes body, "move it to the newest release's tag, or delete it"
  end
end
