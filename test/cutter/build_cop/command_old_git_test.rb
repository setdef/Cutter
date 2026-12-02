# frozen_string_literal: true

require "test_helper"
require "support/build_cop_command_test_case"

class BuildCopCommandOldGitTest < BuildCopCommandTestCase
  def initialize(name)
    super
    @github = FakeCI.new(error: Cutter::OldGit.new("the build cop needs git 2.40 or later"))
  end

  def test_stops_without_saying_that_a_rerun_helps
    assert_equal [1, "the build cop needs git 2.40 or later\n"], [command, summary]
  end

  def test_gives_the_message_alone_as_the_error_annotation
    command

    assert_equal "::error::the build cop needs git 2.40 or later\n", out.string
  end
end
