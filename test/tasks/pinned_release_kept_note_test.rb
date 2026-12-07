# frozen_string_literal: true

require "test_helper"
require "support/pin_text"
require "tasks/pinned_release"

class PinnedReleaseKeptNoteTest < Minitest::Test
  include PinText

  LINK = "[setdef/Cutter#52](https://example.test/issues/52)."

  def initialize(name)
    super
    @release = PinnedRelease.new("0.3.0", NEW_COMMIT)
  end

  def test_keeps_a_line_that_names_the_release
    line = "Not in v0.3.0 or earlier: #{LINK}\n\n"

    assert_equal line, @release.raise_in(line)
  end

  def test_keeps_a_line_that_names_a_later_release
    line = "Not in v0.10.0 or earlier: #{LINK}\n\n"

    assert_equal line, @release.raise_in(line)
  end

  def test_keeps_a_line_when_any_release_it_names_is_not_below
    line = "Not in v0.3.0, or in v0.1.0 or earlier: #{LINK}\n\n"

    assert_equal line, @release.raise_in(line)
  end

  def test_keeps_a_sentence_that_names_the_release
    text = "Text. Not in v0.3.0 or earlier: #{LINK} More.\n"

    assert_equal text, @release.raise_in(text)
  end

  def test_keeps_a_line_that_names_no_release
    line = "Not in the release before: #{LINK}\n"

    assert_equal line, @release.raise_in(line)
  end

  def test_keeps_a_line_that_links_nothing
    line = "Not in v0.2.0 or earlier, as the changelog says.\n"

    assert_equal line, @release.raise_in(line)
  end
end
