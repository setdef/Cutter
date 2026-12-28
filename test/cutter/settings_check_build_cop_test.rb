# frozen_string_literal: true

require "test_helper"
require "cutter/settings_check"

class SettingsCheckBuildCopTest < Minitest::Test
  DAYS = "is not a number above 0 and at most 400"
  PATTERN = "is not a branch name or pattern with no space"

  def initialize(name)
    super
    @check = Cutter::SettingsCheck
  end

  def test_reads_the_build_cops_settings
    assert_nil problem({ "branches" => ["trunk", "release/*"], "per-push-workflow" => "per-push.yml", "days" => 0.5 })
  end

  def test_reads_a_build_cop_with_no_settings
    assert_nil problem({})
  end

  def test_refuses_a_build_cop_that_is_no_mapping
    assert_equal "build-cop is not a mapping", @check.problem({ "build-cop" => ["trunk"] })&.to_s
  end

  def test_names_a_key_that_is_no_setting_of_the_build_cop
    assert_equal "build-cop.revert is not a setting of the build cop's", problem({ "revert" => true })
  end

  def test_names_each_setting_of_the_wrong_type
    assert_equal "build-cop.branches is not a list", problem({ "branches" => "trunk" })
    assert_equal "build-cop.per-push-workflow is not a string", problem({ "per-push-workflow" => 1 })
  end

  def test_names_the_item_of_branches_that_is_no_pattern
    ["", "release *", "a\tb", "a\n", 1].each do |item|
      words = item.is_a?(String) ? PATTERN : "is not a string"

      assert_equal "build-cop.branches[1] #{words}", problem({ "branches" => ["trunk", item] }), item.inspect
    end
  end

  def test_refuses_a_number_of_days_the_input_would_refuse
    [0, -1, 400.5, 401, "3", nil, true, [3], Float::INFINITY, Float::NAN].each do |days|
      assert_equal "build-cop.days #{DAYS}", problem({ "days" => days }), days.inspect
    end
  end

  def test_reads_the_most_days_the_input_reads
    assert_nil problem({ "days" => 400 })
  end

  private

  def problem(build_cop) = @check.problem({ "build-cop" => build_cop })&.to_s
end
