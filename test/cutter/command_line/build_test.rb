# frozen_string_literal: true

require "stringio"
require "test_helper"
require "tmpdir"
require "support/tagged_repository"
require "cutter/command_line/build"

class CommandLineBuildTest < Minitest::Test
  COMMIT = "0123456789abcdef0123456789abcdef01234567"

  def initialize(name)
    super
    # Where each test's build writes the git commands it runs.
    @trace = StringIO.new
  end

  def test_pins_the_commit_a_release_of_cutter_was_built_from
    assert_equal COMMIT, pin(version: "0.9.0", commit: COMMIT).commit
  end

  def test_labels_the_pin_with_the_version_of_a_release
    assert_equal "v0.9.0", pin(version: "0.9.0", commit: COMMIT).label
  end

  def test_labels_the_pin_of_a_build_with_no_release_with_its_version_as_it_is
    assert_equal "0123456", pin(version: "0123456", commit: COMMIT).label
  end

  def test_says_a_checkout_is_unreleased
    assert_equal "unreleased", pin(commit: COMMIT).label
  end

  def test_pins_the_commit_a_checkout_of_cutter_has_checked_out
    TaggedRepository.open({ "exe/cutter" => "" }, []) do |root|
      assert_equal IO.popen(["git", "-C", root, "rev-parse", "HEAD"], &:read).chomp, pin(root).commit
    end
  end

  def test_pins_no_commit_for_a_folder_inside_another_repository
    TaggedRepository.open({ "vendor/cutter/exe/cutter" => "" }, []) do |root|
      assert_nil pin(File.join(root, "vendor/cutter")).commit
    end
  end

  def test_pins_no_commit_outside_a_repository
    Dir.mktmpdir { assert_nil pin(it).commit }
  end

  def test_traces_the_git_commands_it_runs
    Dir.mktmpdir { pin(it) }

    assert_match(/\A\+ git -C .* rev-parse --show-toplevel\n/, @trace.string)
  end

  private

  def pin(*, **) = Cutter::CommandLine::Build.new(*, **).pin(@trace)
end
