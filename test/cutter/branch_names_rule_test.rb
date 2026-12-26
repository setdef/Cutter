# frozen_string_literal: true

require "test_helper"
require "cutter/settings_check"

class BranchNamesRuleTest < Minitest::Test
  PACKAGES = { "packages" => [{ "prefix" => "gems/invoice/", "changelog" => "a.md" }] }.freeze
  NESTED = "since git keeps no branch under another branch's name"

  def test_takes_two_names_that_can_stand_side_by_side
    assert_empty problems({ "trunk" => "main", "stable" => "main-stable" },
                          { "trunk" => "team/main", "stable" => "team/stable" })
  end

  def test_refuses_one_name_for_both
    assert_equal "stable is trunk's name too, and one branch can't be both; trunk is called trunk when the file has " \
                 "no such key", *problems({ "trunk" => "main", "stable" => "main" })
  end

  def test_refuses_the_name_that_the_other_has_by_default
    assert_equal ["trunk is stable's name too, and one branch can't be both; stable is called stable when the file " \
                  "has no such key", "stable is trunk's name too, and one branch can't be both; trunk is called " \
                                     "trunk when the file has no such key"],
                 problems({ "trunk" => "stable" }, { "stable" => "trunk" })
  end

  def test_refuses_a_name_that_is_a_folder_of_the_other_or_in_it
    assert_equal ["stable can't be a branch beside trunk's, #{NESTED}"] * 2,
                 problems({ "trunk" => "main", "stable" => "main/stable" },
                          { "trunk" => "live/main", "stable" => "live" })
  end

  def test_refuses_a_name_that_is_a_folder_of_a_packages_release_branches
    found = problems({ "trunk" => "gems", **PACKAGES }, { "stable" => "gems/invoice", **PACKAGES },
                     { "trunk" => "gems/invoice/release", **PACKAGES })

    assert_equal(%w[trunk stable trunk], found.map { it[/\w+/] })
    assert_equal "trunk is a folder of a package's release branches, such as invoice/release/1.0, and git keeps no " \
                 "branch under another branch's name", found.first
  end

  def test_takes_a_name_in_the_folder_of_a_package
    assert_empty problems({ "trunk" => "gems/invoice/main", **PACKAGES })
  end

  private

  def problems(*documents) = documents.filter_map { Cutter::SettingsCheck.problem(it)&.to_s }
end
