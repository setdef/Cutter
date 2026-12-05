# frozen_string_literal: true

require "test_helper"
require "support/cutter_test_case"
require "support/closed_pipe"

# A reader that stops reading, as `head -1` does, is no error of cutter's.
class CommandLineClosedPipeTest < CutterTestCase
  def test_ends_quietly_with_the_status_a_shell_gives_a_program_that_sigpipe_ended
    answering { raise Errno::EPIPE }

    assert_equal [141, "", ""], cutter("boom")
  end

  def test_ends_quietly_when_standard_output_is_closed_for_the_help
    err = StringIO.new
    status = Cutter::CommandLine::Program.new({}, ClosedPipe.new, err, StringIO.new).run(%w[help])

    assert_equal [141, ""], [status, err.string]
  end

  def test_ends_quietly_when_it_flushes_standard_output_into_a_closed_pipe
    # The text of a short answer waits in a buffer until the end.
    buffered = Class.new(StringIO) { def flush = raise(Errno::EPIPE) }.new
    err = StringIO.new
    status = Cutter::CommandLine::Program.new({}, buffered, err, StringIO.new).run(%w[help])

    assert_equal [141, ""], [status, err.string]
  end

  def test_lists_the_status_in_its_help
    assert_includes cutter("help")[1], "  141  The reader of standard output stopped reading, as head does\n"
  end

  def test_says_nothing_with_debug_either
    answering { raise Errno::EPIPE }

    assert_equal [141, "", ""], cutter("boom", "--debug")
  end
end
