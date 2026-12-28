# frozen_string_literal: true

require "test_helper"
require "cutter/tree_change"
require "cutter/tree_entry"

class TreeChangeTest < Minitest::Test
  FILE = Cutter::TreeEntry.new("100644", "blob", "a" * 40)
  EDITED = Cutter::TreeEntry.new("100644", "blob", "b" * 40)
  BEFORE = { "CHANGELOG.md" => FILE, "README.md" => FILE, "gone.rb" => FILE,
             "vendor/lib" => Cutter::TreeEntry.new("160000", "commit", "c" * 40) }.freeze
  # The changelog edited, a file gone, a file added, and a submodule moved.
  CHANGE = Cutter::TreeChange.new(BEFORE, BEFORE.except("gone.rb").merge(
                                            "CHANGELOG.md" => EDITED, "added.rb" => FILE,
                                            "vendor/lib" => Cutter::TreeEntry.new("160000", "commit", "d" * 40)
                                          ))
  # Allows the changelog alone.
  Changelog = Struct.new(:path) do
    def allows?(_change, path) = path == self.path
  end

  def self.folder(sha) = Cutter::TreeEntry.new("040000", "tree", sha * 40)

  def test_lists_each_path_one_tree_lacks_or_whose_entry_differs
    assert_equal ["CHANGELOG.md", "gone.rb", "vendor/lib", "added.rb"], CHANGE.paths
  end

  def test_lists_the_files_of_a_folder_but_not_the_folder
    change = Cutter::TreeChange.new({ "docs" => TreeChangeTest.folder("e"), "docs/page.md" => FILE },
                                    { "docs" => TreeChangeTest.folder("f"), "docs/page.md" => EDITED })

    assert_equal ["docs/page.md"], change.paths
  end

  def test_rewrites_a_file_both_trees_hold_with_one_mode
    rewritten = ["CHANGELOG.md", "gone.rb", "added.rb", "vendor/lib"].map { CHANGE.rewritten?(it) }

    assert_equal [true, false, false, false], rewritten
  end

  def test_rewrites_no_file_whose_mode_changed
    executable = Cutter::TreeChange.new(BEFORE, { "README.md" => Cutter::TreeEntry.new("100755", "blob", "a" * 40) })

    refute executable.rewritten?("README.md")
  end

  def test_rewrites_a_file_to_its_new_contents_alone
    rewritten = ["b" * 40, "a" * 40].map { CHANGE.rewritten_to?("CHANGELOG.md", it) }

    assert_equal [true, false], rewritten
  end

  def test_finds_the_first_path_beyond_what_is_allowed
    assert_equal "gone.rb", CHANGE.beyond(Changelog.new("CHANGELOG.md"))
  end

  def test_finds_nothing_beyond_what_is_allowed
    edited = Cutter::TreeChange.new(BEFORE, BEFORE.merge("CHANGELOG.md" => EDITED))

    assert_nil edited.beyond(Changelog.new("CHANGELOG.md"))
  end

  def test_compares_nothing_when_github_cuts_a_listing_short
    github = Object.new
    github.define_singleton_method(:entries) { { "before" => BEFORE }[it] }

    assert_nil Cutter::TreeChange.between(github, "before", "after")
  end
end
