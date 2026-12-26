# frozen_string_literal: true

require "test_helper"
require "support/stable_move_test_case"

class StableMoveAppTest < StableMoveTestCase
  STAYS = "stable stays at 1a0b0c0: GitHub refused the run's token a branch at 4f2a9c1, the commit of v1.1.0, " \
          "whose workflow files differ from those on the default branch; give the release workflow a GitHub App " \
          "with the app-id input and the app-private-key secret, or move stable yourself"

  def test_moves_stable_with_the_apps_token_when_the_workflow_files_differ
    move(stable: RELEASED, differing: true, app: true)

    assert_equal [:minted, FakeStable::Moved.new("stable", TAGGED, RELEASED, :app)], github.requests.last(2)
  end

  def test_says_it_moved_stable_with_the_apps_token
    move(stable: RELEASED, differing: true, app: true)

    assert_equal "Moved stable from 1a0b0c0 to 4f2a9c1, the commit of v1.1.0, with the GitHub App's token, since " \
                 "GitHub refused the run's token a branch there.\n", summary
  end

  def test_moves_stable_without_an_app_where_another_branchs_tip_has_the_workflow_files
    move(stable: RELEASED, differing: :elsewhere)

    assert_equal [[FakeStable::Moved.new("stable", TAGGED, RELEASED, :run)],
                  "Moved stable from 1a0b0c0 to 4f2a9c1, the commit of v1.1.0.\n"], [moved, summary]
  end

  def test_mints_nothing_when_the_workflow_files_are_the_same
    move(stable: RELEASED, app: true)

    assert_equal [FakeStable::Moved.new("stable", TAGGED, RELEASED, :run)], moved
  end

  def test_warns_and_succeeds_without_an_app_when_the_workflow_files_differ
    assert_equal [0, [], "#{STAYS}\n", "::warning::#{STAYS}\n"],
                 [move(stable: RELEASED, differing: true), moved, summary, annotations]
  end

  def test_says_it_created_no_stable_without_an_app
    move(differing: true)

    assert_match(/\ACutter created no stable: GitHub refused the run's token a branch at 4f2a9c1,/, summary)
  end

  def test_warns_with_the_apps_problem_and_succeeds_when_the_move_needs_the_app
    problem = "the app-id input is set, but the record step got no app-private-key secret"

    assert_equal [0, [], "#{problem}\n", "::warning::#{problem}\n"],
                 [move(stable: RELEASED, differing: true, app: problem), moved, summary, annotations]
  end

  def test_minds_no_problem_of_the_app_when_the_move_needs_none
    assert_equal [0, 1], [move(stable: RELEASED, app: "a problem"), moved.size]
  end
end
