# frozen_string_literal: true

require "test_helper"
require "support/changelog_fixture"
require "support/changelog_repository"

class DatedChangelogCheckRevertTest < Minitest::Test
  PLAIN = ChangelogFixture.new
  EDITED = PLAIN.entry("A beginning.")
  RECORD = StreamCommit.new(changelog: PLAIN.recorded, subject: "chore: record v0.2.0 in the changelog",
                            author: "github-actions[bot]",
                            committer_email: "41898282+github-actions[bot]@users.noreply.github.com")

  def test_finds_nothing_in_the_revert_of_a_commit_that_edited_a_dated_section
    assert_empty ChangelogRepository.problems_of(PLAIN, EDITED, StreamCommit.reverting(1, PLAIN), trunk: 1)
  end

  def test_finds_nothing_in_the_revert_of_a_commit_with_a_record_commit_between
    record = RECORD.with(changelog: EDITED.recorded)
    revert = StreamCommit.reverting(1, PLAIN.recorded)

    assert_empty ChangelogRepository.problems_of(PLAIN, EDITED, record, revert, trunk: 2)
  end

  def test_finds_nothing_in_the_revert_of_a_record_commit
    assert_empty ChangelogRepository.problems_of(PLAIN, RECORD, StreamCommit.reverting(1, PLAIN), trunk: 1)
  end
end
