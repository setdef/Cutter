# frozen_string_literal: true

require "test_helper"
require "support/pinned_docs"

class ExamplePinsFilesTest < Minitest::Test
  include PinnedDocs

  def test_keeps_the_line_endings_and_other_bytes_of_a_page
    write("docs/a.md", "caf\xC3\xA9\r\n#{pin.chomp}\r\n")
    raise_pins

    assert_equal "caf\xC3\xA9\r\n#{raised.chomp}\r\n".b, read("docs/a.md")
  end

  def test_skips_a_folder_whose_name_ends_in_md
    FileUtils.mkdir_p(File.join(root, "docs", "folder.md"))

    assert_empty raise_pins
  end
end
