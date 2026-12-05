# frozen_string_literal: true

require "test_helper"
require "support/carry_step_test_case"

class CarryStepPolicyTest < CarryStepTestCase
  OFF = "backports: {fixed: [], security: []}\n"
  RETIRED = "release/1.0 takes no fix, since the backport policy keeps it living for neither kind.\n"

  def test_follows_the_default_policy_without_a_policy
    hold(settings: nil)

    assert_equal "Carried 1111111 onto release/1.0 in ccccccc, and started ci.yml there.\n",
                 published.last
  end

  def test_cuts_a_living_lines_missing_branch_with_the_first_fix_it_takes
    hold(tips: {}, branches: {})

    assert_equal [0, "Cut release/1.0 from v1.0.3 with 1111111 carried onto it in ccccccc, and started ci.yml " \
                     "there.\n"], published
  end

  def test_carries_nothing_onto_a_branch_the_policy_keeps_living_for_neither_kind
    hold(settings: OFF)

    assert_equal [0, RETIRED], published
  end

  def test_closes_the_issue_of_a_line_the_policy_retired
    hold(settings: OFF)

    published

    assert_equal [[], ["carry release/1.0"]], desk.settled
  end

  def test_says_nothing_of_a_branch_with_no_tag_of_its_minor_version_and_closes_its_issue
    hold(tags: { "v1.1.0" => V110 }, releases: %w[v1.1.0])

    assert_equal [[0, ""], [[], ["carry release/1.0"]]], [published, desk.settled]
  end

  def test_says_nothing_of_its_own_branch_with_no_tag_of_its_minor_version
    hold(tags: { "v1.1.0" => V110 }, releases: %w[v1.1.0], jobs: [Cutter::Job.new(9, "release", nil)])

    assert_equal [0, ""], line_run
  end

  def test_says_nothing_of_a_retired_line_that_has_no_branch_and_closes_its_issue
    hold(tips: {}, branches: {}, settings: OFF)

    assert_equal [[0, ""], [[], ["carry release/1.0"]]], [published, desk.settled]
  end

  def test_carries_onto_a_line_only_the_kinds_of_fix_it_lives_for
    hold(settings: "backports:\n  fixed: []\n  security:\n    - newest-minors: 1\n")

    assert_equal "release/1.0 lacks no fix of the kinds it takes, released from trunk up to v1.1.0.\n",
                 published.last
  end

  def test_carries_nothing_onto_a_line_past_its_end_of_life
    hold(settings: "#{POLICY}  end-of-life:\n    release/1.0: \"2026-12-03\"\n")

    assert_equal [0, RETIRED], published
  end

  def test_carries_nothing_onto_its_own_line_once_the_policy_retired_it
    hold(settings: OFF, jobs: [Cutter::Job.new(9, "release", nil)])

    assert_equal [0, RETIRED], line_run
  end
end
