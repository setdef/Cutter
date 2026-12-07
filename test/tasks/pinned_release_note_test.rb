# frozen_string_literal: true

require "test_helper"
require "support/pin_text"
require "tasks/pinned_release"

class PinnedReleaseNoteTest < Minitest::Test
  include PinText

  LINK = "[setdef/Cutter#52](https://example.test/issues/52)."

  def initialize(name)
    super
    @release = PinnedRelease.new("0.3.0", NEW_COMMIT)
  end

  def test_drops_a_line_that_names_an_earlier_release
    assert_equal "# Title\n\nText.\n", @release.raise_in("# Title\n\nNot in v0.2.0 or earlier: #{LINK}\n\nText.\n")
  end

  def test_drops_a_line_that_names_two_earlier_releases
    note = "Not in v0.2.1, or in v0.2.0 or earlier: #{LINK}"

    assert_equal "# Title\n\nText.\n", @release.raise_in("# Title\n\n#{note}\n\nText.\n")
  end

  def test_drops_a_line_at_the_end_of_a_page
    assert_equal "Text.\n", @release.raise_in("Text.\n\nNot in v0.2.0 or earlier: #{LINK}\n")
  end

  def test_drops_a_line_that_ends_in_a_windows_line_break
    assert_equal "# Title\r\n\r\nText.\r\n",
                 @release.raise_in("# Title\r\n\r\nNot in v0.2.0 or earlier: #{LINK}\r\n\r\nText.\r\n")
  end

  def test_drops_the_sentence_in_a_paragraph
    text = "It stays found (see [x](#x)). Not in v0.2.0 or earlier: #{LINK} A release without it fails.\n"

    assert_equal "It stays found (see [x](#x)). A release without it fails.\n", @release.raise_in(text)
  end

  def test_drops_the_sentence_that_starts_a_paragraph
    assert_equal "Text follows.\n", @release.raise_in("Not in v0.2.0 or earlier: #{LINK} Text follows.\n")
  end

  def test_drops_the_sentence_that_ends_a_paragraph
    assert_equal "Text.\n", @release.raise_in("Text. Not in v0.2.0 or earlier: #{LINK}\n")
  end

  def test_drops_every_line_of_a_page
    other = LINK.sub("52", "106")
    text = "Not in v0.1.0 or earlier: #{LINK}\n\nText.\n\nNot in v0.2.0 or earlier: #{other}\n"

    assert_equal "Text.\n", @release.raise_in(text)
  end

  def test_drops_a_line_and_raises_the_pins_beside_it
    assert_equal "#{raised}text\n", @release.raise_in("Not in v0.2.0 or earlier: #{LINK}\n\n#{pin}text\n")
  end
end
