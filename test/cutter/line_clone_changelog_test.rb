# frozen_string_literal: true

require "test_helper"
require "support/line_carry_test_case"

class LineCloneChangelogTest < LineCarryTestCase
  def test_skips_a_fix_when_the_lines_changelog_has_no_unreleased_section
    server.push_onto("release/1.0", { "CHANGELOG.md" => "# Changelog\n" }, "docs: empty the changelog")
    push_fix

    assert_equal ["CHANGELOG.md on release/1.0 has no ## [Unreleased] heading"], picked
  end

  def test_skips_a_fix_when_the_line_has_no_changelog
    server.remove_from("release/1.0", "CHANGELOG.md")
    push_fix

    assert_equal ["CHANGELOG.md is not a file on release/1.0"], picked
  end

  def test_skips_a_fix_when_the_lines_changelog_has_a_byte_that_isnt_text
    latin = "## [Unreleased]\n\n- café\n".encode(Encoding::ISO_8859_1)
    server.push_onto("release/1.0", { "CHANGELOG.md" => latin }, "docs: name the cafe")
    push_fix

    assert_equal ["CHANGELOG.md on release/1.0 is not UTF-8"], picked
  end
end
