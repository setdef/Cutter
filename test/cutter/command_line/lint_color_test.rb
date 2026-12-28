# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"

class LintColorTest < LintTestCase
  BOLD = "\e[1m"
  RED = "\e[31m"
  GREEN = "\e[32m"
  RESET = "\e[0m"

  def test_marks_each_file_with_a_problem_and_the_count_on_a_terminal
    add(SETTINGS => "title: 3\n")
    on_terminal(:out, :err)

    assert_equal "#{BOLD}.config/cutter.yml:1:1:#{RESET} title is not a string\n#{RED}1 problem in 1 file.#{RESET}\n",
                 lint[1]
  end

  def test_marks_the_line_of_no_problem_on_a_terminal
    on_terminal(:out)

    assert_equal "#{GREEN}No problems in CHANGELOG.md.#{RESET}\n", lint[1]
  end

  def test_marks_what_cutter_couldnt_answer_on_a_terminal
    on_terminal(:err)

    assert_equal "#{RED}cutter:#{RESET} can't read nope.yml: No such file or directory\n", lint("nope.yml").last
  end

  def test_marks_the_answer_where_force_color_is_set
    set("FORCE_COLOR" => "1", "TERM" => "dumb")

    assert_equal "#{GREEN}No problems in CHANGELOG.md.#{RESET}\n", lint[1]
  end
end
