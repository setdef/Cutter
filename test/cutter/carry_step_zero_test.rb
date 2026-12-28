# frozen_string_literal: true

require "test_helper"
require "support/carry_step_test_case"

class CarryStepZeroTest < CarryStepTestCase
  # Trunk released 0.12.0, and the release of v0.11.1, the newest tag of 0.11,
  # was deleted.
  ZERO = { tags: { "v0.10.0" => "1" * 40, "v0.11.0" => "2" * 40, "v0.11.1" => V103, "v0.12.0" => V110 },
           releases: %w[v0.10.0 v0.11.0 v0.12.0], tips: {}, branches: {}, settings: nil }.freeze
  CUT = "Cut release/0.11 from v0.11.1 with 1111111 carried onto it in ccccccc, and started ci.yml there.\n"

  def test_cuts_the_newest_line_from_its_newest_tag_with_a_security_fix
    release_zero("Security")

    assert_equal [0, CUT], published("v0.12.0")
  end

  def test_carries_no_other_fix_without_a_policy
    release_zero("Fixed")

    assert_equal [0, "release/0.11 lacks no fix of the kinds it takes, up to v0.12.0.\n"], published("v0.12.0")
  end

  def test_carries_a_fix_by_the_projects_policy
    release_zero("Fixed", settings: POLICY)

    assert_equal [0, CUT], published("v0.12.0")
  end

  def test_carries_what_its_own_line_lacks_once_the_lines_run_passed
    line = { "release/0.11" => "a" * 40 }
    release_zero("Security", tips: line, branches: line, jobs: [Cutter::Job.new(9, "release", nil)])

    assert_equal [0, "Carried 1111111 onto release/0.11 in ccccccc, and started ci.yml there.\n"],
                 line_run(branch: "release/0.11")
  end

  private

  def release_zero(kind, **state)
    @clones = FakeLineClones.new(fixes: [CarrierFixtures.under(kind)])
    hold(**ZERO, **state)
  end
end
