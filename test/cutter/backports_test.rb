# frozen_string_literal: true

require "test_helper"
require "support/backports_test_case"

class BackportsTest < BackportsTestCase
  def test_carries_nothing_without_a_policy
    assert_empty Cutter::Backports::NONE.living(lines, NOW)
  end

  def test_carries_a_kind_with_no_rules_nowhere
    assert_empty living({ "fixed" => [], "security" => [] })
  end

  def test_names_the_newest_minors_below_trunks
    assert_equal [["release/3.0", [:fixed]], ["release/2.2", [:fixed]]],
                 living({ "fixed" => [{ "newest-minors" => 2 }] })
  end

  def test_names_the_newest_minor_of_each_of_the_newest_majors_below_trunks_minor
    @released = "2.1.0"

    assert_equal %w[release/2.0 release/1.1], living({ "security" => [{ "newest-majors" => 2 }] }).map(&:first)
  end

  def test_names_a_line_for_each_kind_whose_rules_name_it
    policy = { "fixed" => [{ "newest-minors" => 1 }],
               "security" => [{ "newest-minors" => 1 }, { "newest-majors" => 3 }] }

    assert_equal [["release/3.0", %i[fixed security]], ["release/2.2", [:security]], ["release/1.1", [:security]]],
                 living(policy)
  end
end
