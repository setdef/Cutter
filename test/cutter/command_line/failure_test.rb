# frozen_string_literal: true

require "test_helper"
require "support/cutter_test_case"

class CommandLineFailureTest < CutterTestCase
  def test_says_it_was_interrupted
    answering { raise Interrupt }

    assert_equal [130, "", "Interrupted\n"], cutter("boom")
  end

  def test_names_an_unexpected_error_in_one_line_and_says_to_run_with_debug
    answering { raise "the settings say title: Invoice" }

    assert_equal [2, "", "cutter: an unexpected RuntimeError stopped it; run it again with --debug\n"], cutter("boom")
  end

  def test_shows_an_unexpected_errors_trace_with_debug
    answering { raise "out of range" }
    err = cutter("boom", "--debug").last

    assert_includes err, "report it, with this trace, on the Cutter forum, https://forum.setdef.com/c/cutter\n"
    assert_includes err, "failure_test.rb"
  end

  def test_shows_an_unexpected_errors_trace_when_debug_is_set
    answering { raise "out of range" }

    assert_includes cutter("boom", env: { "DEBUG" => "1" }).last, "failure_test.rb"
  end

  def test_shows_no_trace_when_debug_is_empty
    answering { raise "out of range" }

    assert_equal 1, cutter("boom", env: { "DEBUG" => "" }).last.lines.size
  end
end
