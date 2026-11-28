# frozen_string_literal: true

require "test_helper"
require "support/changelog_test_case"

# What the reader leaves out of `## [Unreleased]`: the lines of an HTML
# comment, from the line that opens `<!--` to the line that closes `-->`.
class ChangelogSkippedTest < ChangelogTestCase
  def test_skips_the_list_items_in_a_comment_of_several_lines
    under("Added", "<!--\n- Hidden.\n-->\n- Reads CSV.\n")

    assert_equal ["Reads CSV."], texts
  end

  def test_skips_a_heading_and_a_release_heading_in_a_comment
    under("Added", "- Reads CSV.\n<!--\n### Breaking\n## [0.3.2]\n-->\n\n- Writes CSV.\n")

    assert_equal [nil, ["Reads CSV.", "Writes CSV."]], [problem, texts]
  end

  def test_skips_a_comment_of_one_line
    under("Added", "<!-- - Hidden. -->\n- Reads CSV.\n")

    assert_equal ["Reads CSV."], texts
  end

  def test_ends_a_comment_at_the_line_that_closes_it
    under("Added", "<!-- Start\n  - Hidden. -->\n- Reads CSV.\n")

    assert_equal ["Reads CSV."], texts
  end

  def test_skips_an_indented_comment
    under("Added", "- Reads CSV.\n  <!--\n  - Hidden.\n  -->\n\n- Writes CSV.\n")

    assert_equal ["Reads CSV.", "Writes CSV."], texts
  end

  def test_skips_the_rest_of_the_section_after_a_comment_that_never_closes
    under("Added", "- Reads CSV.\n\n<!--\n- Hidden.\n\n## [0.3.2]\n\n- Older.\n")

    assert_equal ["Reads CSV."], texts
  end

  def test_does_not_open_a_fence_in_a_comment
    under("Added", "<!--\n```\n-->\n- Reads CSV.\n")

    assert_equal ["Reads CSV."], texts
  end

  def test_skips_the_lines_of_a_comment_of_a_changelog_with_crlf_line_endings
    under("Added", "<!--\n- Hidden.\n-->\n- Reads CSV.\n".gsub("\n", "\r\n"))

    assert_equal ["Reads CSV."], texts
  end
end
