# frozen_string_literal: true

require "test_helper"
require "support/changelog_fixture"
require "support/changelog_repository"

class DatedChangelogCheckFirstTest < Minitest::Test
  PLAIN = ChangelogFixture.new
  NO_HEADING = "## [0.1.0] - 2026-01-01\n\n- A start.\n"

  def test_finds_nothing_in_a_commit_that_adds_a_changelog_with_no_dated_section
    assert_empty ChangelogRepository.problems_of(nil, PLAIN.without_dated_section)
  end

  def test_finds_nothing_in_the_root_commit_of_a_repository_with_no_changelog
    assert_empty ChangelogRepository.problems_of(nil)
  end

  def test_finds_a_root_commit_that_starts_with_a_dated_section
    assert_equal 1, ChangelogRepository.problems_of(PLAIN).size
  end

  def test_says_why_it_cannot_tell_the_dated_sections_in_a_changelog_without_an_unreleased_heading
    assert_match(/\A\h{7} \(docs: edit the changelog\): CHANGELOG.md has no ## \[Unreleased\] heading, so its dated /,
                 ChangelogRepository.problems_of(PLAIN, NO_HEADING).first)
  end
end
