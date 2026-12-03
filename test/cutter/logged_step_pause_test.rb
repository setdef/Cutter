# frozen_string_literal: true

require "test_helper"
require "stringio"
require "support/logged_text"
require "support/step_environment"
require "cutter/logged_step"

class LoggedStepPauseTest < Minitest::Test
  include LoggedText

  PAUSE = /\A::stop-commands::(\h{32})\z/

  def test_pauses_workflow_commands_around_a_line_that_starts_with_two_colons
    first, line, last = logged("::error::forged").lines(chomp: true)

    assert_match PAUSE, first
    assert_equal ["::error::forged", "::#{first[PAUSE, 1]}::"], [line, last]
  end

  def test_pauses_for_a_command_on_a_later_line_of_a_text
    assert_match PAUSE, first_line_of("fine\n::add-mask::x")
  end

  def test_pauses_for_a_command_after_leading_whitespace
    assert_match PAUSE, first_line_of("  ::warning::x")
  end

  def test_pauses_for_a_command_after_a_carriage_return
    assert_match PAUSE, first_line_of("fine\r::add-mask::x")
  end

  def test_pauses_for_the_older_command_prefix
    assert_match PAUSE, first_line_of("##[error]x")
  end

  def test_uses_a_token_of_its_own_for_each_text
    tokens = Array.new(2) { first_line_of("::error::x")[PAUSE, 1] }

    refute_equal(*tokens)
  end

  private

  def first_line_of(text) = logged(text).lines.fetch(0).chomp
end
