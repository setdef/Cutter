# frozen_string_literal: true

require "test_helper"
require "support/changelog_test_case"

# What the reader leaves out of `## [Unreleased]`: the lines of a fenced code
# block, as CommonMark reads them.
class ChangelogFencedTest < ChangelogTestCase
  def test_skips_the_list_items_in_a_fenced_code_block
    under("Added", "```markdown\n- Hidden.\n### Breaking\n```\n- Reads CSV.\n")

    assert_equal [nil, ["Reads CSV."]], [problem, texts]
  end

  def test_skips_a_code_block_fenced_with_tildes
    under("Added", "~~~\n- Hidden.\n~~~\n- Reads CSV.\n")

    assert_equal ["Reads CSV."], texts
  end

  def test_ends_a_fence_at_a_line_of_the_same_character_at_least_as_long
    under("Added", "````\n```\n- Hidden.\n~~~~\n- Hidden too.\n`````  \n- Reads CSV.\n")

    assert_equal ["Reads CSV."], texts
  end

  def test_does_not_end_a_fence_at_a_closing_line_that_has_more_after_it
    under("Added", "```\n```ruby\n- Hidden.\n```\n- Reads CSV.\n")

    assert_equal ["Reads CSV."], texts
  end

  def test_skips_an_indented_fence_and_its_comment_marks
    under("Added", "- Reads CSV.\n  ```\n  <!--\n  - Hidden.\n  ```\n\n- Writes CSV.\n")

    assert_equal ["Reads CSV.", "Writes CSV."], texts
  end

  def test_skips_the_rest_of_the_section_after_a_fence_that_never_closes
    under("Added", "- Reads CSV.\n\n```\n- Hidden.\n\n## [0.3.2]\n\n- Older.\n")

    assert_equal ["Reads CSV."], texts
  end

  def test_does_not_open_a_fence_with_backticks_in_its_info_string
    under("Added", "```not a fence```\n- Reads CSV.\n")

    assert_equal ["Reads CSV."], texts
  end

  def test_does_not_open_a_comment_in_a_fence
    under("Added", "```\n<!--\n```\n- Reads CSV.\n")

    assert_equal ["Reads CSV."], texts
  end

  def test_leaves_out_the_lines_of_a_fence_from_the_entry_around_it
    under("Added", "- Reads CSV.\n```\n- Hidden.\n```\n  Then more.\n")

    assert_equal ["Reads CSV.\n  Then more."], texts
  end
end
