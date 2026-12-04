# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"

class LintLinkedSettingsTest < LintTestCase
  # What cutter lint says of .config/cutter.yml when it is a symbolic link.
  LINKED = "cutter: can't read .config/cutter.yml: it is a symbolic link, or is in a folder that is one, and cutter " \
           "lint reads no settings file through one\n"

  def test_refuses_settings_that_are_a_symbolic_link_to_a_file
    add(".config/keep" => "")

    assert_equal [2, "", LINKED], linked(SETTINGS => "elsewhere.yml")
  end

  def test_refuses_settings_that_are_a_symbolic_link_to_something_that_is_no_file
    add(".config/keep" => "")

    assert_equal [2, "", LINKED], linked(SETTINGS => "elsewhere")
  end

  def test_refuses_settings_in_a_folder_that_is_a_symbolic_link
    assert_equal [2, "", LINKED], linked(".config" => "elsewhere")
  end

  def test_reads_settings_that_it_is_given_through_a_symbolic_link
    assert_equal [0, "No problems in cutter.yml, CHANGELOG.md.\n", ""],
                 linked({ "cutter.yml" => "elsewhere.yml" }, "cutter.yml")
  end

  private

  def linked(links, *words)
    # Where a link may point: a file, a folder that holds the settings
    # file, and a folder that holds no file of that name.
    add("elsewhere.yml" => "title: Invoice\n", "elsewhere/cutter.yml" => "title: Invoice\n")
    links.each { |name, target| link(name, target) }
    lint(*words)
  end
end
