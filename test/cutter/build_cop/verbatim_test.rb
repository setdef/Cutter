# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/verbatim"

class BuildCopVerbatimTest < Minitest::Test
  def test_puts_a_backslash_before_each_character_markdown_could_read_as_markup
    assert_shown "\\*a\\* \\`b\\` \\[c\\](http\\://example.com) \\<d\\> \\&e \\| \\~f\\~ \\#1 \\@g \\:h\\: i\\_j\\\\k",
                 "*a* `b` [c](http://example.com) <d> &e | ~f~ #1 @g :h: i_j\\k"
  end

  def test_leaves_the_punctuation_that_changes_nothing_in_a_sentence
    assert_shown "build (macos-arm64) v1.2, 50% done!", "build (macos-arm64) v1.2, 50% done!"
  end

  def test_writes_each_run_of_whitespace_and_control_characters_as_one_space
    assert_shown "lint \\# Heading - item build (macos arm64)",
                 "  lint\r\n# Heading\n\n- item\t  build  (macos  arm64)\n"
  end

  def test_keeps_a_name_on_one_line_without_marking_it_up
    name = Cutter::BuildCop::Verbatim.new("lint\n*a*\nCo-authored-by: Eve")

    assert_equal "lint *a* Co-authored-by: Eve", name.on_a_line
  end

  private

  def assert_shown(expected, text) = assert_equal(expected, Cutter::BuildCop::Verbatim.new(text).to_s)
end
