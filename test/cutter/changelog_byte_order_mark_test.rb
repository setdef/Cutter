# frozen_string_literal: true

require "test_helper"
require "support/changelog_test_case"

# A UTF-8 byte-order mark at the start of a changelog's text.
class ChangelogByteOrderMarkTest < ChangelogTestCase
  def test_reads_a_changelog_that_starts_with_a_byte_order_mark
    read("\uFEFF#{EXAMPLE}")

    assert_equal [nil, 3], [problem, texts.size]
  end

  def test_reads_a_byte_order_mark_before_a_heading_on_the_first_line_of_a_changelog_with_crlf_line_endings
    read("\uFEFF#{EXAMPLE}".gsub("\n", "\r\n"))

    assert_equal [nil, 3], [problem, texts.size]
  end

  def test_strips_one_byte_order_mark_only
    read("\uFEFF\uFEFF#{EXAMPLE}")

    assert_equal "has no ## [Unreleased] heading", problem
  end
end
