# frozen_string_literal: true

require "test_helper"
require "support/changelog_test_case"

class VersionsTest < ChangelogTestCase
  def test_raises_the_middle_number_of_a_0_x_y_release_for_a_breaking_entry
    # This class pins the rules and examples of docs/explanation/versions.md, each
    # as the page gives it, for its example changelog.
    assert_equal "0.4.0", after("0.3.2")
  end

  def test_raises_the_major_number_from_1_0_0_on_for_a_breaking_entry
    assert_equal "2.0.0", after("1.3.2")
  end

  def test_raises_the_last_number_of_a_0_x_y_release_for_an_added_entry
    read(EXAMPLE.sub(/^### Changed\n\n.*\n\n/, ""))

    assert_equal "0.3.3", after("0.3.2")
  end

  def test_raises_the_minor_number_from_1_0_0_on_for_an_added_entry
    read(EXAMPLE.sub(/^### Changed\n\n.*\n\n/, ""))

    assert_equal "1.4.0", after("1.3.2")
  end

  def test_raises_the_patch_number_from_1_0_0_on_for_a_fix_alone
    under("Fixed", "- `invoice void` no longer fails on an invoice with no lines.\n")

    assert_equal "1.3.3", after("1.3.2")
  end

  def test_raises_the_last_number_of_a_0_x_y_release_for_a_fix_alone
    under("Fixed", "- `invoice void` no longer fails on an invoice with no lines.\n")

    assert_equal "0.3.3", after("0.3.2")
  end

  def test_counts_a_changed_entry_as_minor_from_1_0_0_on
    under("Changed", "- `invoice total` rounds to cents.\n")

    assert_equal "1.4.0", after("1.3.2")
  end

  def test_counts_a_deprecated_entry_as_minor_from_1_0_0_on
    under("Deprecated", "- `invoice total --raw`.\n")

    assert_equal "1.4.0", after("1.3.2")
  end

  def test_counts_a_security_entry_as_a_patch
    under("Security", "- `invoice export` escapes formulas.\n")

    assert_equal "1.3.3", after("1.3.2")
  end

  def test_makes_the_first_release_zero_point_one
    assert_equal "0.1.0", after(nil)
  end
end
