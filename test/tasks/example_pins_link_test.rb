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

  def test_skips_a_page_that_is_a_link_to_a_file_in_the_working_copy_outside_the_readme_and_docs
    write("lib/secret.rb", pin)
    link(File.join(root, "lib", "secret.rb"), "docs/link.md")

    assert_empty raise_pins
    assert_equal pin, read("lib/secret.rb")
  end

  def test_raises_a_page_that_is_a_link_to_a_file_inside_the_folder
    write("docs/real.md", pin)
    link(File.join(root, "docs", "real.md"), "docs/link.md")

    raise_pins

    assert_equal raised, read("docs/real.md")
  end
end
