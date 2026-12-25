# frozen_string_literal: true

require "test_helper"
require "cutter/changelog"
require "support/unrecorded_line"

class EarlierRecordsTest < Minitest::Test
  UNRECORDED = %w[v1.0.1 v1.0.0 v0.9.0].freeze

  def initialize(name)
    super
    @github = UnrecordedLine.holding
  end

  def test_gives_each_release_back_to_the_newest_that_the_changelog_lists
    assert_equal %w[v1.0.1 v1.0.0], missing_from("## [0.9.0] - 2026-01-01").map(&:tag)
  end

  def test_gives_each_release_with_its_entries_and_the_day_github_published_it_in_utc
    assert_equal ["## [1.0.0] - 2026-11-01", "", "### Added", "", "- A feature."], missing_from("")[1].section
  end

  def test_asks_for_no_date_when_the_changelog_lists_the_release_before
    assert_empty missing_from("## [1.0.1] - 2026-11-01")
    refute_includes @github.requests, :published_at
  end

  def test_stops_at_a_release_whose_changelog_listed_nothing
    assert_equal UNRECORDED, missing_from("").map(&:tag)
  end

  def test_gives_every_release_when_the_changelog_lists_none
    @github = UnrecordedLine.holding(UnrecordedLine::TAGS.except("v0.8.0"))

    assert_equal UNRECORDED, missing_from("").map(&:tag)
  end

  def test_passes_over_a_pre_release
    tags = UnrecordedLine::TAGS
    @github = UnrecordedLine.holding(tags.merge("v1.0.0-beta.1" => tags.fetch("v0.9.0")))

    assert_equal UNRECORDED, missing_from("").map(&:tag)
  end

  private

  def missing_from(sections)
    UnrecordedLine.before_the_newest(@github).missing_from(Cutter::Changelog.new("## [Unreleased]\n\n#{sections}\n"))
  end
end
