# frozen_string_literal: true

require "test_helper"
require "support/changelog_fixture"
require "support/changelog_repository"

class DatedChangelogCheckRecordTest < Minitest::Test
  PLAIN = ChangelogFixture.new
  RECORD = StreamCommit.new(changelog: PLAIN.recorded, subject: "chore: record v0.2.0 in the changelog",
                            author: "github-actions[bot]",
                            committer_email: "41898282+github-actions[bot]@users.noreply.github.com")
  RELEASE = RECORD.with(subject: "chore: release v0.2.0")

  def test_finds_nothing_in_the_bots_record_of_a_release
    assert_empty ChangelogRepository.problems_of(PLAIN, RECORD)
  end

  def test_finds_nothing_in_the_bots_release_commit
    assert_empty ChangelogRepository.problems_of(PLAIN, RELEASE)
  end

  def test_finds_a_release_commit_that_a_person_made
    assert_equal 1, ChangelogRepository.problems_of(PLAIN, RELEASE.with(author: "Kerrick Long")).size
  end

  def test_finds_a_release_commit_that_edits_an_older_section
    edited = PLAIN.recorded.to_s.sub("### Added", "### Changed")

    assert_equal 1, ChangelogRepository.problems_of(PLAIN, RELEASE.with(changelog: edited)).size
  end

  def test_finds_the_record_of_a_release_that_a_person_made
    assert_equal 1, ChangelogRepository.problems_of(PLAIN, RECORD.with(author: "Kerrick Long")).size
  end

  def test_finds_the_record_of_a_release_that_a_person_committed_under_the_bots_name
    assert_equal 1, ChangelogRepository.problems_of(PLAIN, RECORD.with(committer_email: "kerrick@example.test")).size
  end

  def test_finds_a_commit_of_the_bot_that_is_no_record
    assert_equal 1, ChangelogRepository.problems_of(PLAIN, RECORD.with(subject: "docs: edit the changelog")).size
  end
end
