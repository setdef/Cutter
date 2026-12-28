# frozen_string_literal: true

require "test_helper"
require "support/backports_test_case"

class BackportsTest < BackportsTestCase
  def test_follows_the_default_policy_without_a_mapping
    assert_equal [["release/3.0", %i[fixed security]], ["release/2.2", [:security]]], living({})
  end

  def test_follows_the_default_policy_as_the_policy_of_a_project_with_no_file
    named = Cutter::Backports::DEFAULT.living(lines, NOW).map { |line, kinds| [line.branch, kinds] }

    assert_equal living({}), named
  end

  def test_gives_a_kind_the_mapping_leaves_out_its_default_rules
    assert_equal [["release/3.0", [:security]], ["release/2.2", [:security]]], living({ "fixed" => [] })
  end

  def test_gives_a_kind_the_mapping_leaves_out_its_default_rules_beside_the_other_kinds_own
    assert_equal [["release/3.0", [:fixed]], ["release/2.2", [:fixed]]],
                 living({ "security" => [], "fixed" => [{ "newest-minors" => 2 }] })
  end

  def test_caps_the_default_rules_by_the_end_of_life_dates
    assert_equal [["release/3.0", %i[fixed security]]], living({ "end-of-life" => { "release/2.2" => "2026-12-03" } })
  end

  def test_carries_a_kind_with_no_rules_nowhere
    assert_empty living({ "fixed" => [], "security" => [] })
  end

  def test_names_the_newest_minors_below_trunks
    assert_equal [["release/3.0", [:fixed]], ["release/2.2", [:fixed]]],
                 living({ "fixed" => [{ "newest-minors" => 2 }], "security" => [] })
  end

  def test_names_the_newest_minor_of_each_of_the_newest_majors_below_trunks_minor
    @released = "2.1.0"

    assert_equal %w[release/2.0 release/1.1], living({ "security" => [{ "newest-majors" => 2 }] }).map(&:first)
  end

  def test_names_every_line_for_more_newest_minors_than_a_machine_word_holds
    assert_equal %w[release/3.0 release/2.2 release/2.1 release/2.0 release/1.1 release/1.0 release/0.9],
                 living({ "fixed" => [{ "newest-minors" => 2**64 }] }).map(&:first)
  end

  def test_names_every_majors_newest_line_for_more_newest_majors_than_a_machine_word_holds
    assert_equal %w[release/3.0 release/2.2 release/1.1 release/0.9],
                 living({ "fixed" => [{ "newest-majors" => 2**64 }] }).map(&:first)
  end

  def test_names_a_line_for_each_kind_whose_rules_name_it
    policy = { "fixed" => [{ "newest-minors" => 1 }],
               "security" => [{ "newest-minors" => 1 }, { "newest-majors" => 3 }] }

    assert_equal [["release/3.0", %i[fixed security]], ["release/2.2", [:security]], ["release/1.1", [:security]]],
                 living(policy)
  end
end
