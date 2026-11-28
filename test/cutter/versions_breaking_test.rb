# frozen_string_literal: true

require "test_helper"
require "support/changelog_test_case"

class VersionsBreakingTest < ChangelogTestCase
  def test_counts_every_removed_entry_as_breaking_for_a_0_x_y_release
    # Where docs/explanation/versions.md says an entry breaks something.
    under("Removed", "- `invoice print`.\n")

    assert_equal "0.4.0", after("0.3.2")
  end

  def test_counts_every_removed_entry_as_breaking_from_1_0_0_on
    under("Removed", "- `invoice print`.\n")

    assert_equal "2.0.0", after("1.3.2")
  end

  def test_counts_a_marker_only_at_the_start_of_an_entry
    under("Changed", "- `invoice total` rounds to cents. **Breaking:** it kept every digit before.\n")

    assert_equal "1.4.0", after("1.3.2")
  end

  def test_counts_a_marked_entry_as_breaking_under_any_heading
    under("Fixed", "- **Breaking:** `invoice void` refuses a paid invoice.\n")

    assert_equal "2.0.0", after("1.3.2")
  end
end
