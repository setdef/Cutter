# frozen_string_literal: true

require "test_helper"
require "stringio"
require "support/logged_text"
require "support/step_environment"
require "cutter/logged_step"

class LoggedStepTest < Minitest::Test
  include LoggedText

  def test_writes_each_summary_line_to_the_log_as_plain_text
    line = "4f2a9c1 would release as v0.4.0: CHANGELOG.md lists 1 new entry under Unreleased, under Added."

    assert_equal "#{line}\n", logged(line)
  end

  def test_writes_the_lines_of_one_text_in_order
    assert_equal "first\nsecond\n", logged("first\nsecond")
  end

  def test_still_appends_the_text_to_the_summary_file
    StepEnvironment.open do |env|
      Cutter::LoggedStep.new(env, StringIO.new).summarize("::error::x")

      assert_equal "::error::x\n", File.read(env.fetch("GITHUB_STEP_SUMMARY"))
    end
  end

  def test_writes_no_pause_for_a_text_that_holds_no_command_prefix
    refute_match(/stop-commands/, logged("Nothing to release: CHANGELOG.md lists nothing new since v0.3.2."))
  end

  def test_writes_no_pause_for_two_colons_inside_a_line
    assert_equal "failed with Errno::ECONNREFUSED\n", logged("failed with Errno::ECONNREFUSED")
  end
end
