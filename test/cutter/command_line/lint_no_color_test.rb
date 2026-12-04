# frozen_string_literal: true

require "test_helper"
require "support/lint_test_case"

class LintNoColorTest < LintTestCase
  PLAIN = "No problems in CHANGELOG.md.\n"

  def test_marks_nothing_where_no_terminal_shows_it
    on_terminal(:err)

    assert_equal PLAIN, lint[1]
  end

  def test_marks_nothing_for_no_color
    on_terminal(:out)

    assert_equal PLAIN, lint("--no-color")[1]
  end

  def test_marks_nothing_where_no_color_is_set
    on_terminal(:out)
    set("NO_COLOR" => "1", "FORCE_COLOR" => "1")

    assert_equal PLAIN, lint[1]
  end

  def test_marks_nothing_on_a_dumb_terminal
    on_terminal(:out)
    set("TERM" => "dumb", "NO_COLOR" => "")

    assert_equal PLAIN, lint[1]
  end

  def test_marks_nothing_in_json
    on_terminal(:out)

    assert_equal "{\n", lint("--json")[1].lines.first
  end

  def test_marks_nothing_in_a_log_of_github_actions
    set("FORCE_COLOR" => "1")

    assert_equal PLAIN, lint("--format", "github")[1]
  end
end
