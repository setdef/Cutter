# frozen_string_literal: true

require "test_helper"
require "support/release_archives_test_case"

class ReleaseArchivesRefusalTest < ReleaseArchivesTestCase
  def test_writes_nothing_when_one_platforms_app_cant_be_built
    assert_equal ["arm64-darwin failed", false], refused(FledgeShell.new(unbuilt: "arm64-darwin"))
  end

  def test_writes_nothing_when_the_app_shows_another_version
    assert_equal ["the app shows cutter 1.1.0, not cutter 1.2.0", false],
                 refused(FledgeShell.new(shown: "cutter 1.1.0"))
  end

  def test_writes_nothing_when_the_app_finds_a_problem
    assert_equal ["cutter lint failed", false], refused(FledgeShell.new(lint: nil))
  end

  def test_refuses_a_computer_that_can_try_none_of_the_apps
    assert_equal ["no archive of cutter is for x86_64-darwin-24, so none can be tried", false],
                 refused(FledgeShell.new, "x86_64-darwin-24")
  end

  private

  def refused(...)
    error = assert_raises(RuntimeError) { write(...) }
    [error.message, File.exist?(folder)]
  end
end
