# frozen_string_literal: true

require "test_helper"
require "support/build_cop_settings_test_case"

class BuildCopCommandSettingsStopTest < BuildCopSettingsTestCase
  PROBLEM = "Cutter can't use .config/cutter.yml at 4f2a9c1: build-cop.days is not a number above 0 and at most 400"

  def test_files_the_setup_issue_for_a_file_it_cant_use_and_asks_github_nothing_else
    with_file("build-cop: {days: 0}\n")

    status = command(ISSUES)

    assert_equal [0, [TITLE], []], [status, filed.map(&:title), github.requests]
  end

  def test_says_in_the_issue_which_key_is_wrong
    with_file("build-cop: {days: 0}\n")
    command(ISSUES)

    assert_includes body, PROBLEM
  end

  def test_says_in_the_issue_to_put_the_file_right
    with_file("build-cop: {days: 0}\n")
    command(ISSUES)

    assert_includes body, "put right `.config/cutter.yml`, at the key the message gives"
  end

  def test_fails_with_the_problem_as_an_error_with_issues_off
    with_file("build-cop: [trunk]\n")

    assert_equal [1, "::error::Cutter can't use .config/cutter.yml at 4f2a9c1: build-cop is not a mapping\n"],
                 [command, out.string]
  end

  def test_stops_for_a_file_it_cant_use_whatever_the_inputs_say
    with_file("days: 3\n")

    assert_equal [1, "action=none\ncommit=\nrun=\n"], [command("CUTTER_DAYS" => "3"), outputs]
  end
end
