# frozen_string_literal: true

require "test_helper"
require "support/changelog_repository"
require "support/release_line_changelog"

class DatedChangelogCheckReleaseLineRangeTest < Minitest::Test
  def test_finds_a_persons_commit_below_the_tip_of_a_release_branch
    tagged = ReleaseLineChangelog.new([:feature], "0.9.0")
    fix = StreamCommit.new(changelog: ReleaseLineChangelog.new(%i[feature first], "0.9.0"))
    persons = StreamCommit.new(changelog: ReleaseLineChangelog.new([], "1.0.1", "0.9.0"),
                               subject: "chore: record v1.0.1 in the changelog")
    later = fix.with(changelog: ReleaseLineChangelog.new([:second], "1.0.1", "0.9.0"))

    assert_equal 1, ChangelogRepository.problems_of(ReleaseLineChangelog.new([], "0.9.0"), tagged, fix, persons, later,
                                                    trunk: 1).size
  end
end
