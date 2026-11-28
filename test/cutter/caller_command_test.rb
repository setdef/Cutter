# frozen_string_literal: true

require "test_helper"
require "stringio"
require "tmpdir"
require "cutter/caller_command"

class CallerCommandTest < Minitest::Test
  # Ruby, which every machine that runs the tests has, in place of bash.
  SHELL = [Gem.ruby, "-e"].freeze

  def initialize(name)
    super
    @log = StringIO.new
  end

  def test_runs_nothing_for_no_command
    assert_nil Cutter::CallerCommand.new("", @log, shell: ["no-such-shell"]).problem(Dir.pwd, {})
  end

  def test_runs_in_the_folder_with_the_variables
    Dir.mktmpdir do |folder|
      command('File.write("VERSION", ENV.fetch("CUTTER_VERSION"))').problem(folder, { "CUTTER_VERSION" => "0.4.0" })

      assert_equal "0.4.0", File.read(File.join(folder, "VERSION"))
    end
  end

  def test_says_how_a_failing_command_exited
    assert_equal "the record-command exited with 3", command("exit 3").problem(Dir.pwd, {})
  end

  def test_finds_nothing_wrong_with_a_command_that_passes
    assert_nil command("exit 0").problem(Dir.pwd, {})
  end

  def test_writes_what_the_command_writes_to_the_log
    command('puts "raised"; warn "to 0.4.0"').problem(Dir.pwd, {})

    assert_equal ["raised", "to 0.4.0"], @log.string.lines(chomp: true).sort
  end

  def test_stops_at_the_first_line_that_fails_as_a_step_with_shell_bash_does
    assert_equal "the record-command exited with 1", bash("false\ntrue").problem(Dir.pwd, {})
  end

  def test_fails_when_a_command_of_a_pipeline_fails_as_a_step_with_shell_bash_does
    assert_equal "the record-command exited with 1", bash("false | true").problem(Dir.pwd, {})
  end

  private

  def bash(script) = Cutter::CallerCommand.new(script, @log)

  def command(ruby) = Cutter::CallerCommand.new(ruby, @log, shell: SHELL)
end
