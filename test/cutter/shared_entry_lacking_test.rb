# frozen_string_literal: true

require "test_helper"
require "support/shared_entry_test_case"

class SharedEntryLackingTest < SharedEntryTestCase
  VERSION = { "path" => "gems/{package}/VERSION", "before" => "", "after" => "" }.freeze
  JSON = { "path" => "npm/{package}/package.json", "kind" => "package.json" }.freeze

  def test_says_nothing_of_a_package_that_has_no_such_place
    hold("gems/report/needs.yml" => %(pdf-invoice: "0.3.2"\n), "gems/pdf-invoice/VERSION" => "0.3.2\n")

    assert_empty stated(NEEDS, VERSION).to_a
  end

  def test_names_an_entry_that_covers_no_place_of_any_package
    hold("gems/report/needs.yml" => %(tax: "0.3.2"\ninvoice: "latest"\n))

    assert_equal ["version-files[0], whose paths are gems/*/needs.yml, covers no place that states a version of any " \
                  "package", "version-files[1], whose path is gems/{package}/VERSION, covers no place that states a " \
                             "version of any package"].sort, behind(NEEDS, VERSION).sort
  end

  def test_covers_the_one_line_of_a_path_whichever_version_it_states
    hold("gems/invoice/VERSION" => "0.3.1\n", "npm/invoice/package.json" => json("0.3.0"))

    assert_equal ["gems/invoice/VERSION states 0.3.1", "npm/invoice/package.json states 0.3.0"],
                 behind(VERSION, JSON)
  end

  def test_covers_a_pin_at_the_version_a_shared_path_states
    hold("gems/invoice/VERSION" => "0.3.3\n", "gems/report/needs.yml" => %(invoice: "0.3.3"\n))

    assert_equal ["gems/invoice/VERSION states 0.3.3", "gems/report/needs.yml states 0.3.3 on line 1"],
                 behind(NEEDS, VERSION)
  end
end
