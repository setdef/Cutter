# frozen_string_literal: true

require "test_helper"
require "cutter/settings_check"

class SettingsCheckPathsTest < Minitest::Test
  PACKAGE = { "prefix" => "invoice/", "changelog" => "gems/invoice/CHANGELOG.md" }.freeze
  LONG = "a" * 65

  def initialize(name)
    super
    @check = Cutter::SettingsCheck
  end

  def test_gives_no_steps_for_a_problem_with_the_whole_file
    assert_empty steps(["changelog"])
    assert_empty steps({ 1 => "x" })
  end

  def test_gives_the_key_of_a_setting_that_is_wrong_or_is_none
    assert_equal ["title"], steps({ "title" => 3 })
    assert_equal ["branches"], steps({ "branches" => ["trunk"] })
  end

  def test_gives_the_whole_key_where_a_message_cuts_it
    assert_equal [LONG], steps({ LONG => 1 })
  end

  def test_gives_the_index_of_an_item_that_is_wrong_as_a_whole
    assert_equal ["packages", 1], steps({ "packages" => [PACKAGE, 3] })
    assert_equal ["packages", 0], steps({ "packages" => [{ "prefix" => "invoice/" }] })
  end

  def test_gives_the_key_inside_an_item
    assert_equal ["packages", 0, "prefix"], steps({ "packages" => [PACKAGE.merge("prefix" => 3)] })
    assert_equal ["packages", 1, "changelog"], steps({ "packages" => [PACKAGE, PACKAGE.merge("changelog" => "")] })
  end

  def test_gives_the_prefix_that_repeats_an_earlier_one
    assert_equal ["packages", 1, "prefix"], steps({ "packages" => [PACKAGE, PACKAGE] })
  end

  def test_gives_the_place_of_a_problem_in_the_backport_policy
    assert_equal %w[backports end-of-life main], steps({ "backports" => { "end-of-life" => { "main" => "x" } } })
    assert_equal ["backports", "fixed", 0], steps({ "backports" => { "fixed" => [{}] } })
    assert_equal ["backports", "security", 0, "newest-minors"],
                 steps({ "backports" => { "security" => [{ "newest-minors" => 0 }] } })
  end

  def test_gives_the_place_of_a_problem_in_the_build_cop_settings
    assert_equal %w[build-cop days], steps({ "build-cop" => { "days" => 0 } })
    assert_equal ["build-cop", "branches", 1], steps({ "build-cop" => { "branches" => ["trunk", "a b"] } })
  end

  private

  def steps(document) = @check.problem(document).path.steps
end
