# frozen_string_literal: true

require "test_helper"
require "cutter/had_already"
require "support/carrier_test_case"

class CarrierLeftOutTest < CarrierTestCase
  CONFLICT = "its cherry-pick conflicts in lib/total.rb"

  def test_gives_a_person_the_fix_the_line_lacks_and_why_beside_the_fixes_it_carried
    clone_with(fixes: [ROUNDS, DUE], problems: { ROUNDS.sha => CONFLICT })

    assert_includes told, "Cutter skipped on release/1.0 1111111, since #{CONFLICT}."
  end

  def test_keeps_the_issue_open_of_a_line_whose_other_fixes_it_carried
    clone_with(fixes: [ROUNDS, DUE], problems: { ROUNDS.sha => CONFLICT })

    assert_empty outcome.cleared
  end

  def test_names_in_the_issue_no_fix_whose_change_the_line_has
    clone_with(fixes: [ROUNDS, DUE], problems: { ROUNDS.sha => Cutter::HadAlready.new("release/1.0"),
                                                 DUE.sha => CONFLICT })

    refute_includes told, "1111111"
  end

  def test_leaves_one_issue_for_a_line_whose_push_github_refused_too
    clone_with(fixes: [ROUNDS, DUE], problems: { ROUNDS.sha => CONFLICT }, push: :refused)

    assert_equal 1, outcome.concerns.size
  end

  def test_has_no_issue_for_a_line_that_has_the_change_of_every_fix
    clone_with(fixes: [ROUNDS], problems: { ROUNDS.sha => Cutter::HadAlready.new("release/1.0") })

    assert_equal [[], ["carry release/1.0"]], [outcome.concerns, outcome.cleared]
  end

  private

  def told = outcome.concerns.fetch(0).body("Run 7")
end
