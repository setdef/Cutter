# frozen_string_literal: true

require "test_helper"
require "cutter/tree_entry"

class TreeEntryTest < Minitest::Test
  FILE = Cutter::TreeEntry.new("100644", "blob", "a" * 40)

  def test_keys_an_entry_by_its_mode_type_and_sha
    assert_equal ["100644", "blob", "a" * 40], FILE.key
  end

  def test_gives_its_kind_as_its_mode_and_type
    assert_equal %w[100644 blob], FILE.kind
  end

  def test_is_a_folder_only_as_a_tree
    assert_equal [false, true], [FILE.folder?, Cutter::TreeEntry.new("040000", "tree", "a" * 40).folder?]
  end

  def test_is_a_file_only_as_a_blob
    assert_equal [true, false], [FILE.blob?, Cutter::TreeEntry.new("160000", "commit", "a" * 40).blob?]
  end
end
