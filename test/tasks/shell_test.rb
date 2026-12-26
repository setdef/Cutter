# frozen_string_literal: true

require "test_helper"
require_relative "../../tasks/shell"

class ShellTest < Minitest::Test
  RUBY = [Gem.ruby, "--disable-gems", "-e"].freeze
  PASSING = [*RUBY, "print 'a b'"].freeze
  FAILING = [*RUBY, "print 'why'; exit 1"].freeze

  def test_returns_what_a_command_writes
    assert_equal "a b", Shell.new.read(*PASSING)
  end

  def test_raises_with_what_a_failed_command_wrote
    error = assert_raises(RuntimeError) { Shell.new.read(*FAILING) }

    assert_equal "#{FAILING.join(' ')} failed\nwhy", error.message
  end

  def test_names_every_command_that_failed_and_none_that_passed
    commands = [[*RUBY, "exit 1"], [*RUBY, "exit"], [*RUBY, "exit 2"]]
    error = assert_raises(RuntimeError) { Shell.new.run_at_once(commands) }

    assert_equal "#{commands.first.join(' ')}, and #{commands.last.join(' ')} failed", error.message
  end

  def test_passes_when_every_command_does
    assert_nil Shell.new.run_at_once([[*RUBY, "exit"]])
  end
end
