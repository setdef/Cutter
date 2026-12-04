# frozen_string_literal: true

require "stringio"
require "support/canned_command"
require "cutter/command_line/program"

class CutterTestCase < Minitest::Test
  def initialize(name)
    super
    # cutter runs in the test's process, with a command `boom` beside its
    # own, which answers what the test gives it.
    @answer = -> { 0 }
    @boom = CannedCommand.new { @answer.call }
  end

  private

  def cutter(*words, env: {})
    out = StringIO.new
    err = StringIO.new
    status = Cutter::CommandLine::Program.new(env, out, err, StringIO.new, commands: { "boom" => @boom }).run(words)
    # The exit status, and what cutter wrote on standard output and standard
    # error.
    [status, out.string, err.string]
  end

  def answering(&answer)
    @answer = answer
  end

  def boom_operands = @boom.operands
end
