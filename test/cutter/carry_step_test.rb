# frozen_string_literal: true

require "test_helper"
require "support/carry_step_test_case"

class CarryStepTest < CarryStepTestCase
  def test_carries_a_release_from_trunk_onto_each_line_below_it
    assert_equal [0, "Carried 1111111 onto release/1.0 in ccccccc, and started ci.yml there.\n" \
                     "release/1.0 exists already, so Cutter cut no branch.\n"], published
  end

  def test_closes_the_issue_of_each_line_with_nothing_for_a_person
    published

    assert_equal [[], ["carry release/1.0"]], desk.settled
  end

  def test_closes_no_issue_of_a_line_whose_ci_run_hasnt_ended
    hold(verdicts: { "release/1.0" => :running })

    published

    assert_equal [[], []], desk.settled
  end

  def test_hands_the_desk_a_line_that_a_person_has_to_put_right
    hold(verdicts: { "release/1.0" => :failed })

    published

    assert_equal [["`release/1.0` is red, and fixes wait for it"], []], desk.settled
  end

  def test_warns_and_succeeds_when_github_fails
    hold(error: Cutter::GitHub::Error.new("GitHub answered 502 to GET /matching-refs"))

    assert_equal [0, "GitHub answered 502 to GET /matching-refs; a later run carries fixes onto the release lines\n"],
                 published
  end

  def test_carries_nothing_and_warns_when_cutter_cant_use_the_settings_file
    hold(settings: "title: 1\n")

    assert_equal [0, "Cutter can't use .config/cutter.yml at 4f2a9c1: title is not a string\n"], published
  end

  def test_carries_onto_each_line_of_the_packages_the_settings_file_gives
    line = { "invoice/release/1.0" => "a" * 40 }
    hold(settings: "packages:\n  - {prefix: invoice/, changelog: CHANGELOG.md}\n",
         tags: { "invoice/v1.0.3" => V103, "invoice/v1.1.0" => V110 }, releases: %w[invoice/v1.0.3 invoice/v1.1.0],
         tips: line, branches: line)

    assert_equal [0, "Carried 1111111 onto invoice/release/1.0 in ccccccc, and started ci.yml there.\n" \
                     "invoice/release/1.0 exists already, so Cutter cut no branch.\n"], published("invoice/v1.1.0")
  end

  def test_warns_and_succeeds_without_a_token
    @github = Class.new(FakeLines) { def problem = "no token" }.new

    assert_equal [0, "the carry step got no GitHub token on standard input\n"], published
  end

  def test_carries_nothing_from_a_release_off_trunk
    assert_equal [0, ""], published("v1.0.3", "4" * 40)
  end

  def test_carries_nothing_and_cuts_nothing_before_the_first_stable_release
    hold(tags: { "v0.4.0" => V110 }, tips: { "release/0.3" => "a" * 40 })

    assert_equal [0, ""], published("v0.4.0")
  end
end
