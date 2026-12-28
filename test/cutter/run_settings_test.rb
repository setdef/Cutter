# frozen_string_literal: true

require "test_helper"
require "support/run_settings_test_case"

class RunSettingsTest < RunSettingsTestCase
  def test_takes_a_release_lines_names_from_the_default_branch_and_the_rest_from_its_own_file
    settings = read("release/1.0")

    assert_equal ["rake pages", "main", "production"], [settings.record_command, *names(settings)]
  end

  def test_takes_the_names_of_a_packages_release_line_from_there_too
    assert_equal %w[main production], names(read("invoice/release/1.0"))
  end

  def test_takes_the_names_from_there_for_a_line_with_no_settings_file
    hold(SHA => nil)

    assert_equal %w[main production], names(read("release/1.0"))
  end

  def test_goes_by_the_defaults_when_the_default_branch_gives_no_name
    hold(SHA => NAMED, "production" => nil)

    assert_equal %w[trunk stable], names(read("release/1.0"))
  end

  def test_takes_any_other_branchs_names_from_its_own_file_and_asks_for_no_other
    hold(SHA => "trunk: develop\n")

    assert_equal %w[develop stable], names(read("develop"))
    assert_equal [SHA], github.asked
  end

  def test_keeps_its_own_names_when_github_gives_no_default_branch
    hold(SHA => NAMED)

    assert_equal %w[main production], names(read("release/1.0", { "CUTTER_DEFAULT_BRANCH" => "" }))
  end

  def test_says_which_file_it_cant_use_on_the_default_branch
    hold("production" => "changelog: 3\n")

    assert_equal "Cutter can't use .config/cutter.yml on production, the default branch: changelog is not a string",
                 read("release/1.0").problem
  end

  def test_says_first_that_it_cant_use_the_runs_own_file
    hold(SHA => "changelog: 3\n")

    assert_equal "Cutter can't use .config/cutter.yml at 4f2a9c1: changelog is not a string",
                 read("release/1.0").problem
  end
end
