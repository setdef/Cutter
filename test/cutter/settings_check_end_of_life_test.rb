# frozen_string_literal: true

require "test_helper"
require "cutter/key_path"
require "cutter/settings_check"

class SettingsCheckEndOfLifeTest < Minitest::Test
  DATE = "is not a date written YYYY-MM-DD"
  BRANCH = "is not the branch of a release line, such as release/1.0 or invoice/release/1.0"

  def initialize(name)
    super
    @check = Cutter::SettingsCheck
  end

  def test_refuses_an_end_of_life_that_is_no_mapping
    assert_equal "backports.end-of-life is not a mapping", problem(["release/1.0"])
  end

  def test_refuses_an_end_of_life_whose_key_is_no_string
    assert_equal "backports.end-of-life has a key that is not a string", problem({ 1 => "2027-01-01" })
  end

  def test_names_an_end_of_life_whose_key_is_no_lines_branch
    ["release/1.0.1", "release/00.9", "release/1.01", "release/01.0", "trunk", "-/release/1.0", "invoice release/1.0",
     "../release/1.0", "release/1.0\n"].each do |branch|
      assert_equal "#{Cutter::KeyPath.new.key('backports').key('end-of-life').key(branch)} #{BRANCH}",
                   problem({ branch => "2027-01-01" }), branch.inspect
    end
  end

  def test_takes_the_branch_of_any_line
    assert_nil problem({ "release/1.0" => "2027-01-01", "release/0.11" => "2027-01-01",
                         "invoice/release/0.0" => "2027-01-01" })
  end

  def test_names_an_end_of_life_that_is_no_date
    ["2027-02-30", "2027-1-01", "27-01-01", "2027-01-01T00:00:00Z", "", 20_270_101].each do |date|
      assert_equal "backports.end-of-life[\"release/1.0\"] #{DATE}",
                   problem({ "release/1.0" => date }), date.inspect
    end
  end

  private

  def problem(ends) = @check.problem({ "backports" => { "end-of-life" => ends } })&.to_s
end
