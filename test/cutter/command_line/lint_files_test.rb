# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"

class LintFilesTest < LintTestCase
  def test_checks_each_file_it_is_given_in_place_of_the_settings_file
    add(SETTINGS => "title: 3\n", "ci/cutter.yml" => "title: 4\n", "ci/other.yml" => "title: Invoice\n")

    assert_equal "ci/cutter.yml:1:1: title is not a string\n1 problem in 1 file.\n",
                 lint("ci/cutter.yml", "ci/other.yml")[1]
  end

  def test_reads_a_file_it_is_given_from_the_folder_it_runs_in
    add("gems/invoice/cutter.yml" => "title: 3\n")

    assert_equal "cutter.yml:1:1: title is not a string\n1 problem in 1 file.\n",
                 lint_in("gems/invoice", "cutter.yml")[1]
  end

  def test_checks_the_settings_file_it_is_given_with_config
    add("ci/cutter.yml" => "title: 3\n")

    assert_equal "ci/cutter.yml:1:1: title is not a string\n1 problem in 1 file.\n",
                 lint("--config", "ci/cutter.yml")[1]
  end

  def test_reads_settings_from_standard_input_for_a_dash
    pipe("title: 3\n")

    assert_equal "(standard input):1:1: title is not a string\n1 problem in 1 file.\n", lint("--config", "-")[1]
  end

  def test_refuses_a_file_it_cant_read
    assert_equal [2, "", "cutter: can't read nope.yml: No such file or directory\n"], lint("nope.yml")
  end
end
