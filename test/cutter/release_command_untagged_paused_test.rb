# frozen_string_literal: true

require "test_helper"
require "support/untagged_test_case"

class ReleaseCommandUntaggedPausedTest < UntaggedTestCase
  TIP = "9d8e7f6#{'0' * 33}".freeze
  PATH = ".config/cutter.yml"
  PAUSED = "release-without-tag is false in .config/cutter.yml at 9d8e7f6, the tip of trunk, so Cutter doesn't " \
           "release v0.4.0 from 4f2a9c1: once a push to trunk sets it to true or takes it out, the run of that " \
           "commit, or of a later one, releases the changes when it passes"
  UNREADABLE = "Cutter can't use .config/cutter.yml at 9d8e7f6: title is not a string; Cutter can't tell whether " \
               "trunk holds its releases, so Cutter doesn't release v0.4.0 from 4f2a9c1: put the file right, and " \
               "the run of that commit, or of a later one, releases the changes when it passes"

  def test_releases_nothing_once_the_branch_turned_releases_off
    pushed("release-without-tag: false\n")

    assert_equal 0, run_untagged
    assert_released_nothing_and_notes(PAUSED)
  end

  def test_releases_once_the_branch_turned_them_on_again
    pushed("release-without-tag: true\n")
    run_untagged

    assert_equal ["v0.4.0"], github.published.map(&:tag)
  end

  def test_releases_when_the_branch_has_no_such_setting
    pushed("build-cop:\n  days: 3\n")
    run_untagged

    assert_equal ["v0.4.0"], github.published.map(&:tag)
  end

  def test_releases_nothing_while_the_branchs_settings_cant_be_used
    pushed("title: 1\n")
    run_untagged

    assert_released_nothing_and_warns(UNREADABLE)
  end

  def test_releases_nothing_from_a_commit_that_turned_releases_off_whatever_the_branch_says_now
    pushed("release-without-tag: true\n", "release-without-tag: false\n")
    run_untagged

    assert_empty github.created
  end

  def test_releases_nothing_once_the_branch_is_gone
    github.define_singleton_method(:tip_of) { |_branch| nil }
    run_untagged

    assert_released_nothing_and_notes("GitHub has no branch trunk any more, so Cutter doesn't release v0.4.0 from " \
                                      "4f2a9c1")
  end

  def test_leaves_the_release_to_a_later_run_when_github_cant_say
    github.define_singleton_method(:tip_of) { |_| raise Cutter::GitHub::Error, "GitHub answered 502" }
    run_untagged

    assert_released_nothing_and_warns("GitHub answered 502; a later run for trunk releases what this one left")
  end

  private

  def pushed(text, before = "title: Invoice\n")
    # The settings at the branch's tip, and at the run's commit.
    held(trunk: [*HELD.fetch(:trunk), TIP], files: HELD.fetch(:files).merge([PATH, TIP] => text, [PATH, SHA] => before))
  end
end
