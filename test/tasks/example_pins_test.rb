# frozen_string_literal: true

require "test_helper"
require "support/pinned_docs"

class ExamplePinsTest < Minitest::Test
  include PinnedDocs

  def test_raises_a_pin_in_the_readme
    write("README.md", pin)
    raise_pins

    assert_equal raised, read("README.md")
  end

  def test_raises_the_pins_in_every_page_under_docs
    write("docs/a.md", pin)
    write("docs/how-to/deep/b.md", "text\n#{pin}text\n")

    assert_equal %w[docs/a.md docs/how-to/deep/b.md], raise_pins.sort
  end

  def test_names_only_the_pages_it_changed
    write("README.md", "No pin here.\n")
    write("docs/a.md", pin)
    write("docs/b.md", raised)

    assert_equal %w[docs/a.md], raise_pins
  end

  def test_drops_a_stale_note_from_a_page_with_no_pin
    write("docs/a.md", "# A\n\nNot in v0.2.0 or earlier: [x#1](https://example.test/1).\n\nText.\n")

    assert_equal %w[docs/a.md], raise_pins
    assert_equal "# A\n\nText.\n", read("docs/a.md")
  end

  def test_reads_no_file_outside_the_readme_and_docs
    write("CHANGELOG.md", pin)
    write("lib/a.md", pin)

    assert_empty raise_pins
  end
end
