# frozen_string_literal: true

require "test_helper"
require "support/changelog_fixture"
require "support/changelog_repository"

class DatedChangelogCheckRevertShallowTest < Minitest::Test
  PLAIN = ChangelogFixture.new
  EDITED = PLAIN.entry("A beginning.")
  THIRD = EDITED.entry("A third.")
  REVERT = StreamCommit.reverting(1, PLAIN)
  ADVICE = /\ACan't check \h{7}, a revert: .*shallow.*`fetch-depth: 0`.*`git fetch --unshallow`/

  def test_advises_the_whole_history_when_the_clone_lacks_the_parent_of_the_commit_a_revert_names
    assert_match ADVICE, raised_message(2, PLAIN, EDITED, REVERT)
  end

  def test_advises_the_whole_history_when_the_clone_lacks_the_commit_a_revert_names
    assert_match ADVICE, raised_message(2, PLAIN, EDITED, THIRD, REVERT)
  end

  def test_asks_no_remote_for_the_commit_a_revert_names_in_a_partial_clone
    assert_match ADVICE, raised_message(2, PLAIN, EDITED, THIRD, REVERT, filter: "blob:limit=1m")
  end

  def test_advises_the_whole_history_when_the_clone_lacks_only_one_of_the_commits_a_revert_names
    assert_match ADVICE, raised_message(3, PLAIN, EDITED, THIRD, StreamCommit.reverting([2, 1], PLAIN))
  end

  def test_finds_nothing_in_a_revert_whose_commit_and_its_parent_the_clone_holds
    assert_equal [], problems(3, PLAIN, EDITED, REVERT)
  end

  def test_finds_a_revert_that_the_clone_holds_every_commit_for_and_git_cannot_make
    assert_equal 1, problems(4, PLAIN, EDITED, THIRD, REVERT).size
  end

  def test_finds_a_dated_edit_in_a_clone_that_names_no_revert
    assert_equal 1, problems(2, PLAIN, EDITED, THIRD).size
  end

  private

  def problems(depth, *commits, filter: nil)
    ChangelogRepository.of(*commits) { it.copy.shallow(depth, filter:).problems }
  end

  def raised_message(depth, *commits, **) = assert_raises(RuntimeError) { problems(depth, *commits, **) }.message
end
