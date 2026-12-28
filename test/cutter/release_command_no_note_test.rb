# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandNoNoteTest < ReleaseCommandTestCase
  MADE = "chore: release v0.4.0\n\nhttps://github.com/acme/invoice/actions/runs/7 made this commit.\n"

  def test_releases_the_commit_that_the_branch_shows_when_the_note_is_missing
    held(messages: { PREPARED => MADE })

    assert_equal 0, release({}, note: nil)
    assert_equal [["v0.4.0", PREPARED]], created
  end

  def test_asks_nothing_about_a_branch_that_cutter_doesnt_release_from
    release({ "GITHUB_REF_NAME" => "bisect/x" }, note: nil)

    refute_includes github.requests, :own_commits
  end

  def test_releases_nothing_of_a_branch_that_is_gone
    held(branches: { "release/1.0" => [] })

    assert_equal 0, release({ "GITHUB_REF_NAME" => "release/1.0" }, note: nil)
    assert_nothing_out("Nothing to release")
  end
end
