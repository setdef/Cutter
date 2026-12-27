# frozen_string_literal: true

require "test_helper"
require "support/tagged_listings"

class CountedTagTest < Minitest::Test
  EXPORT = "### Added\n\n- `invoice export` writes a CSV file.\n"
  REMOVED = "### Removed\n\n- `invoice void`.\n"
  IMPORT = "### Added\n\n- `invoice import` reads a file.\n"

  def test_judges_each_tag_by_what_it_adds_to_the_counted_tag_before_it
    # 2.1.0 lists the change that 2.0.0 took with it, and no minor version
    # could have that one by itself.
    listed = [EXPORT, REMOVED, "#{REMOVED}\n#{IMPORT}"]

    assert_equal "v2.1.0", TaggedListings.new(listed:).counted_tag
  end

  def test_passes_over_a_tag_whose_version_could_not_have_what_it_listed
    listed = [EXPORT, REMOVED, "#{REMOVED}\n### Removed\n\n- `invoice total`.\n"]

    assert_equal "v2.0.0", TaggedListings.new(listed:).counted_tag
  end

  def test_takes_the_oldest_tag_of_a_line_with_no_release_since_nothing_comes_before_it
    assert_equal "v1.0.0", TaggedListings.new(listed: [REMOVED], releases: []).counted_tag
  end

  def test_takes_a_tag_that_the_changelog_records_as_released_at_its_word
    # A record is made only of a release, so what it listed isn't judged.
    listings = TaggedListings.new(listed: [EXPORT, "#{REMOVED}\n#{IMPORT}"], at_commit: "## [2.0.0] - 2026-11-01\n")

    assert_equal "v2.0.0", listings.counted_tag
  end

  def test_finds_no_tag_before_the_first_one
    assert_nil TaggedListings.new(listed: [], releases: []).counted_tag
  end
end
