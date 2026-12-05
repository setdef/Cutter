# frozen_string_literal: true

require "test_helper"
require "cutter/settings_check"

class SettingsCheckPackagesTest < Minitest::Test
  FORM = "is not letters, digits, and . _ - @, in parts between slashes that don't start with a period"

  def initialize(name)
    super
    @top = Cutter::KeyPath.new
  end

  def test_reads_packages_with_a_prefix_and_a_changelog_each
    assert_nil problem({ "prefix" => "invoice/", "changelog" => "gems/invoice/CHANGELOG.md" },
                       { "prefix" => "receipt/", "changelog" => "gems/receipt/CHANGELOG.md" })
  end

  def test_names_a_package_that_is_no_mapping_by_its_place_in_the_list
    assert_equal "packages[1] is not a mapping", problem({ "prefix" => "a/", "changelog" => "a.md" }, "b/")
  end

  def test_names_a_key_a_package_lacks
    assert_equal ["packages[0] has no changelog", "packages[0] has no prefix"],
                 [problem({ "prefix" => "a/" }), problem({ "changelog" => "a.md" })]
  end

  def test_names_a_key_that_is_no_key_of_a_package
    assert_equal "packages[0].title is not a key of a package",
                 problem({ "prefix" => "a/", "changelog" => "a.md", "title" => "A" })
  end

  def test_holds_a_prefix_to_the_rules_of_the_packages_input_and_names_it_by_its_key_alone
    found = ["../", "-/", 1].map { problem({ "prefix" => it, "changelog" => "a.md" }) }

    assert_equal ["packages[0].prefix #{FORM}", "packages[0].prefix has no letter or digit to title its releases with",
                  "packages[0].prefix is not a string"], found
  end

  def test_holds_a_packages_changelog_to_the_rule_of_a_path
    assert_equal "packages[0].changelog is not a path from the repository's root with no empty part, and no part . " \
                 "or ..", problem({ "prefix" => "a/", "changelog" => "../a.md" })
  end

  def test_names_both_packages_that_give_one_tag_prefix
    assert_equal "packages[2].prefix gives the same tag prefix as packages[0].prefix",
                 problem({ "prefix" => "a/", "changelog" => "a.md" }, { "prefix" => "b/", "changelog" => "b.md" },
                         { "prefix" => "a/", "changelog" => "c.md" })
  end

  private

  def problem(*packages) = Cutter::SettingsCheck::SETTINGS.call({ "packages" => packages }, @top)&.to_s
end
