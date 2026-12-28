# frozen_string_literal: true

require "test_helper"
require "support/release_command_test_case"

class ReleaseCommandLastLookTest < ReleaseCommandTestCase
  CHANGE = "ab12cd3".ljust(40, "0").freeze
  AGAIN = "5a6b7c8".ljust(40, "0").freeze

  def test_releases_nothing_once_a_commit_in_the_version_is_reverted
    reverted(CHANGE)

    assert_equal 0, release
    assert_nothing_out("d00d1e5 reverts ab12cd3, which is in v0.4.0, so this run releases nothing")
  end

  def test_leaves_what_waits_to_the_build_cop
    # Until Cutter's commit is taken back, a run would find it in the way.
    reverted(CHANGE)
    release

    assert_empty started
  end

  def test_releases_the_version_when_an_earlier_one_had_the_commit
    reverted(RELEASED)
    release

    assert_equal [["v0.4.0", PREPARED]], created
  end

  def test_releases_the_version_when_the_revert_is_reverted_too
    reverted(CHANGE, { AGAIN => "revert: y\n\nThis reverts commit #{LATER}." })
    release

    assert_equal [["v0.4.0", PREPARED]], created
  end

  def test_releases_nothing_of_a_first_version_with_a_reverted_commit
    reverted(CHANGE, tags: {}, releases: [])
    release

    assert_empty created
  end

  def test_finishes_the_release_of_a_tag_that_was_out_before_the_revert
    reverted(CHANGE, tags: { "v0.3.2" => RELEASED, "v0.4.0" => PREPARED })
    release

    assert_equal ["v0.4.0"], github.published.map(&:tag)
  end

  private

  def reverted(commit, messages = {}, **)
    held(trunk: [RELEASED, CHANGE, PREPARED, LATER, *messages.keys],
         messages: { PREPARED => "chore: release v0.4.0", LATER => "revert: x\n\nThis reverts commit #{commit}.",
                     **messages }, **)
  end
end
