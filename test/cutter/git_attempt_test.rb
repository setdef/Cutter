# frozen_string_literal: true

require "fileutils"
require "stringio"
require "test_helper"
require "tmpdir"
require "cutter/git"

class GitAttemptTest < Minitest::Test
  def initialize(name)
    super
    @folder = Dir.mktmpdir
    @git = Cutter::Git.new(@folder, StringIO.new)
    @git.run(%w[init -q])
  end

  def teardown = FileUtils.rm_rf(@folder)

  def test_gives_what_git_wrote_and_zero_for_a_command_that_passed
    out, status = @git.attempt(%w[rev-parse --is-inside-work-tree])

    assert_equal ["true\n", 0], [out, status.exitstatus]
  end

  def test_gives_the_status_git_exits_with_for_an_option_it_doesnt_know
    assert_equal 129, @git.attempt(%w[merge-tree --no-such-option]).last.exitstatus
  end

  def test_gives_the_status_git_exits_with_when_it_fails_otherwise
    assert_equal 128, @git.attempt(%w[rev-parse --verify HEAD]).last.exitstatus
  end

  def test_runs_every_command_with_the_variables_it_is_made_with
    settings = { "GIT_CONFIG_COUNT" => "1", "GIT_CONFIG_KEY_0" => "cutter.test", "GIT_CONFIG_VALUE_0" => "set" }
    git = Cutter::Git.new(@folder, StringIO.new, variables: settings)

    assert_equal %W[set\n set\n], [git.attempt(%w[config cutter.test]).first, git.run(%w[config cutter.test])]
  end

  def test_reports_what_git_wrote_on_standard_error_and_whether_it_passed
    out, passed, err = @git.try(%w[rev-parse --verify HEAD])

    assert_equal ["", false, true], [out, passed, err.start_with?("fatal:")]
  end

  def test_keeps_what_git_wrote_on_standard_error_with_a_failure
    failure = assert_raises(Cutter::GitFailure) { @git.run(%w[rev-parse --verify HEAD]) }

    assert_equal ["git rev-parse failed", true], [failure.message, failure.stderr.start_with?("fatal:")]
  end

  def test_has_no_standard_error_for_a_failure_that_didnt_come_from_a_command
    assert_equal "", Cutter::GitFailure.new("git revert failed").stderr
  end
end
