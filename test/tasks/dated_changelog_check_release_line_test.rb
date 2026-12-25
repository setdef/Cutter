# frozen_string_literal: true

require "test_helper"
require "support/changelog_repository"
require "support/release_line_changelog"
require "tasks/record_commit"

class DatedChangelogCheckReleaseLineTest < Minitest::Test
  # Trunk's commit before the tag. In a run for a `release/**` branch, origin/trunk
  # holds the tag's commit, so the check looks at the branch's commits after it.
  EARLIER = ReleaseLineChangelog.new([], "0.9.0")
  # Trunk's commit that v1.0.0 tags, which the release branch is cut from. Its
  # changelog still lists v1.0.0's entries, since trunk records them later.
  TAGGED = ReleaseLineChangelog.new([:feature], "0.9.0")
  FIX = StreamCommit.new(changelog: ReleaseLineChangelog.new(%i[feature first], "0.9.0"), subject: "fix: a first fix")
  RECORD = StreamCommit.new(changelog: ReleaseLineChangelog.new([], "1.0.1", "1.0.0", "0.9.0"), author: RecordCommit::AUTHOR,
                            committer_email: RecordCommit::EMAIL,
                            subject: "chore: record v1.0.1 in the changelog")

  def test_finds_nothing_in_a_release_branch_cut_from_a_tag
    assert_empty ChangelogRepository.problems_of(EARLIER, TAGGED, trunk: 1)
  end

  def test_finds_nothing_in_fixes_carried_onto_a_release_branch
    carried = FIX.with(changelog: ReleaseLineChangelog.new(%i[feature first second], "0.9.0"))

    assert_empty ChangelogRepository.problems_of(EARLIER, TAGGED, FIX, carried, trunk: 1)
  end

  def test_finds_nothing_in_the_record_of_a_patch_on_a_release_branch
    assert_empty ChangelogRepository.problems_of(EARLIER, TAGGED, FIX, RECORD, trunk: 1)
  end

  def test_finds_nothing_in_a_second_patch_after_a_persons_fix_and_a_carried_one
    persons = FIX.with(changelog: ReleaseLineChangelog.new([:second], "1.0.1", "1.0.0", "0.9.0"))
    carried = persons.with(changelog: ReleaseLineChangelog.new(%i[second third], "1.0.1", "1.0.0", "0.9.0"))
    second = RECORD.with(changelog: ReleaseLineChangelog.new([], "1.0.2", "1.0.1", "1.0.0", "0.9.0"),
                         subject: "chore: record v1.0.2 in the changelog")

    assert_empty ChangelogRepository.problems_of(EARLIER, TAGGED, FIX, RECORD, persons, carried, second, trunk: 1)
  end

  def test_finds_nothing_in_the_record_that_trunk_gets_for_a_release_from_a_release_branch
    first = ReleaseLineChangelog.new([], "1.0.0", "0.9.0")
    newer = ReleaseLineChangelog.new([], "1.1.0", "1.0.0", "0.9.0")
    recorded = RECORD.with(changelog: ReleaseLineChangelog.new([], "1.0.1", "1.1.0", "1.0.0", "0.9.0"))

    assert_empty ChangelogRepository.problems_of(first, newer, recorded, trunk: 1)
  end

  def test_finds_a_persons_commit_on_a_release_branch_that_adds_the_patch_section
    persons = RECORD.with(author: "Kerrick Long")

    assert_equal 1, ChangelogRepository.problems_of(EARLIER, TAGGED, FIX, persons, trunk: 1).size
  end

  def test_finds_a_commit_on_a_release_branch_that_edits_an_older_section
    edited = FIX.with(changelog: FIX.changelog.to_s.sub("A start.", "A beginning."))

    assert_equal 1, ChangelogRepository.problems_of(EARLIER, TAGGED, edited, trunk: 1).size
  end
end
