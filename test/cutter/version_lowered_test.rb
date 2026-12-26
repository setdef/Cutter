# frozen_string_literal: true

require "test_helper"
require "support/lowered_test_case"

class VersionLoweredTest < LoweredTestCase
  GONE = { RELEASED => "0.3.2", WROTE => "0.5.0" }.freeze

  def test_lowers_the_version_that_it_wrote_for_a_change_that_is_gone
    past({ GEM => GONE })

    assert_equal [["chore: write v0.4.0 into the version files", version("0.4.0")]], written
  end

  def test_lowers_a_version_that_it_wrote_again_into_a_page_added_later
    past({ GEM => GONE, "docs/a.md" => { RELEASED => "0.1.0", AGAIN => "0.3.2", LAST => "0.5.0" } },
         settings: BOTH, messages: { WROTE => WRITES, LAST => WRITES })

    assert_equal [{ GEM => version("0.4.0"), "docs/a.md" => page("0.4.0") }], pushed
  end

  def test_lowers_the_pages_it_wrote_when_the_revert_put_the_version_file_back
    past({ GEM => { RELEASED => "0.3.2", BREAKING => "0.5.0", LAST => "0.3.2" }, "docs/a.md" => GONE }, settings: BOTH)

    assert_equal [{ GEM => version("0.4.0"), "docs/a.md" => page("0.4.0") }], pushed
  end

  def test_writes_a_page_it_left_behind_before_it_releases
    past({ GEM => { RELEASED => "0.3.2", BREAKING => "0.5.0", LAST => "0.4.0" }, "docs/a.md" => GONE,
           "docs/b.md" => { RELEASED => "0.3.2", LAST => "0.4.0" } }, settings: BOTH)

    assert_equal [[], page("0.4.0")], [github.published, pushed.first&.fetch("docs/a.md")]
  end

  def test_lowers_each_place_beside_one_that_a_revert_put_back
    past({ "docs/a.md" => { RELEASED => %w[0.3.2 0.3.2], WROTE => %w[0.5.0 0.5.0], LAST => %w[0.5.0 0.3.2] } },
         settings: PLACES)

    assert_equal [{ "docs/a.md" => page("0.4.0", "0.4.0") }], pushed
  end

  def test_leaves_a_place_with_an_older_version_as_it_is
    past({ "docs/a.md" => { RELEASED => %w[0.1.0 0.3.2], WROTE => %w[0.1.0 0.5.0] } }, settings: PLACES)

    assert_equal [{ "docs/a.md" => page("0.1.0", "0.4.0") }], pushed
  end

  def test_lowers_a_version_file_it_found_that_the_release_before_did_not_state
    past({ GEM => { RELEASED => "0.3.1", BREAKING => "0.3.2", WROTE => "0.5.0" } },
         settings: "release-without-tag: true\n")

    assert_equal [version("0.4.0")], written.map(&:last)
  end
end
