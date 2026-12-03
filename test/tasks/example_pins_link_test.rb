# frozen_string_literal: true

require "test_helper"
require "support/pinned_docs"

class ExamplePinsLinkTest < Minitest::Test
  include PinnedDocs

  def test_skips_a_page_that_is_a_link_to_a_file_outside_the_folder
    outside = File.join(Dir.mktmpdir, "page.md")
    File.write(outside, pin)
    link(outside, "docs/link.md")

    assert_empty raise_pins
    assert_equal pin, File.read(outside)
  ensure
    FileUtils.remove_entry(File.dirname(outside))
  end

  def test_raises_a_page_that_is_a_link_to_a_file_inside_the_folder
    write("docs/real.md", pin)
    link(File.join(root, "docs", "real.md"), "docs/link.md")

    raise_pins

    assert_equal raised, read("docs/real.md")
  end
end
