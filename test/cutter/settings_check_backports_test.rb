# frozen_string_literal: true

require "test_helper"
require "cutter/settings_check"

class SettingsCheckBackportsTest < Minitest::Test
  COUNT = "is not a whole number above 0"

  def initialize(name)
    super
    @check = Cutter::SettingsCheck
  end

  def test_reads_a_policy_of_every_rule_and_an_end_of_life
    assert_nil problem({ "fixed" => [{ "newest-minors" => 1 }],
                         "security" => [{ "newest-majors" => 2 }, { "released-within-days" => 365 }],
                         "end-of-life" => { "release/1.0" => "2027-06-30", "invoice/release/2.1" => "2027-01-01" } })
  end

  def test_reads_a_policy_with_no_rules
    assert_nil problem({ "fixed" => [], "security" => [], "end-of-life" => {} })
  end

  def test_refuses_a_policy_that_is_no_mapping
    assert_equal "backports is not a mapping", @check.problem({ "backports" => [] })&.to_s
  end

  def test_refuses_a_policy_for_versions_below_one_that_is_neither_true_nor_false
    assert_equal 'backports["before-1.0"] is not true or false', problem({ "before-1.0" => "always" })
  end

  def test_names_a_key_that_is_no_setting_of_the_policy
    assert_equal "backports.feature is not a setting of the backport policy's", problem({ "feature" => [] })
  end

  def test_refuses_rules_that_are_no_list
    assert_equal "backports.fixed is not a list", problem({ "fixed" => { "newest-minors" => 1 } })
  end

  def test_names_a_rule_that_is_no_mapping_of_one_known_key
    assert_equal "backports.security[0] is not a mapping", problem({ "security" => ["newest-minors"] })
    assert_equal "backports.fixed[0].oldest-minors is not a rule of the backport policy's",
                 problem({ "fixed" => [{ "oldest-minors" => 1 }] })
    assert_equal "backports.fixed[0] has no rule", problem({ "fixed" => [{}] })
  end

  def test_refuses_two_rules_in_one_mapping
    assert_equal "backports.fixed[0] gives 2 rules: give each in a mapping of its own",
                 problem({ "fixed" => [{ "newest-minors" => 1, "newest-majors" => 1 }] })
  end

  def test_names_a_count_that_is_no_whole_number_above_zero
    [0, -1, 1.5, "2", nil, true, Float::INFINITY, Float::NAN].each do |count|
      assert_equal "backports.fixed[0].newest-minors #{COUNT}", problem({ "fixed" => [{ "newest-minors" => count }] }),
                   count.inspect
    end
  end

  def test_reads_a_whole_number_written_as_a_float
    assert_nil problem({ "security" => [{ "released-within-days" => 3.0e2 }] })
  end

  private

  def problem(policy) = @check.problem({ "backports" => policy })&.to_s
end
