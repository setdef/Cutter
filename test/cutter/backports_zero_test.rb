# frozen_string_literal: true

require "test_helper"
require "support/backports_test_case"

class BackportsZeroTest < BackportsTestCase
  # Two lines below 0.12, and three from 1.0.0 on.
  VERSIONS = %w[0.10.0 0.11.0 0.11.1 0.12.0 1.0.0 1.1.0 2.0.0].freeze

  def initialize(name)
    super
    @tags = VERSIONS.to_h { ["v#{it}", it.delete(".").ljust(40, "0")] }
    @released = "0.12.0"
  end

  def test_takes_security_fixes_alone_onto_the_newest_line_without_a_policy
    assert_equal [["release/0.11", [:security]]], living({})
  end

  def test_takes_security_fixes_alone_onto_the_last_line_before_1_0_0_at_first
    @released = "1.0.0"

    assert_equal [["release/0.12", [:security]]], living({})
  end

  def test_takes_no_fix_onto_it_without_a_policy_once_a_newer_line_is_there
    @released = "2.0.0"

    assert_equal [["release/1.1", %i[fixed security]]], living({})
  end

  def test_takes_what_a_policys_rules_say_as_from_1_0_0_on
    @released = "1.1.0"
    policy = { "fixed" => [{ "newest-minors" => 3 }], "security" => [{ "newest-majors" => 2 }] }

    assert_equal [["release/1.0", %i[fixed security]], ["release/0.12", %i[fixed security]],
                  ["release/0.11", [:fixed]]], living(policy)
  end

  def test_takes_nothing_once_a_policy_turns_it_off
    assert_empty living({ "security" => [] })
  end

  def test_takes_nothing_onto_a_line_past_its_end_of_life
    assert_empty living({ "end-of-life" => { "release/0.11" => "2026-12-03" } })
  end
end
