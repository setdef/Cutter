# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/hunk"
require "cutter/build_cop/later_hunks"
require "cutter/build_cop/reverted_text"

class BuildCopRevertedTextTest < Minitest::Test
  # Each test gives the commit's changes, and the later commits', by the
  # first lines git writes for them.
  UNDO = lambda do |changes, later, parent, branch|
    hunks = [changes, later].map { Cutter::BuildCop::Hunk.all(it.join("\n")) }
    text = Cutter::BuildCop::RevertedText.new(hunks.first, Cutter::BuildCop::LaterHunks.new(hunks.last))
    text.lines(parent.chars, branch.chars).join if text.whole?
  end

  def test_takes_out_an_added_line_with_a_later_line_below_it
    assert_equal "aL", UNDO.call(["@@ -1,0 +2 @@"], ["@@ -2,0 +3 @@"], "a", "aCL")
  end

  def test_takes_out_an_added_line_with_a_later_line_above_it
    assert_equal "aL", UNDO.call(["@@ -1,0 +2 @@"], ["@@ -1,0 +2 @@"], "a", "aLC")
  end

  def test_takes_out_an_added_line_beside_a_changed_one
    assert_equal "L", UNDO.call(["@@ -1,0 +2 @@"], ["@@ -1 +1 @@"], "a", "LC")
  end

  def test_undoes_every_change_where_later_changes_moved_it
    changes = ["@@ -2 +2,2 @@", "@@ -4,0 +6 @@"]

    assert_equal "LabcdM", UNDO.call(changes, ["@@ -0,0 +1 @@", "@@ -6,0 +8 @@"], "abcd", "LaBBcdCM")
  end

  def test_undoes_nothing_when_a_later_line_is_among_the_added_ones
    assert_nil UNDO.call(["@@ -1,0 +2,2 @@"], ["@@ -2,0 +3 @@"], "a", "aCLC")
  end

  def test_undoes_nothing_when_an_added_line_was_changed
    assert_nil UNDO.call(["@@ -1,0 +2 @@"], ["@@ -2 +2 @@"], "a", "aL")
  end

  def test_undoes_nothing_when_a_later_line_is_beside_a_changed_one
    assert_nil UNDO.call(["@@ -1 +1 @@"], ["@@ -1,0 +2 @@"], "a", "CL")
  end

  def test_undoes_nothing_when_a_later_line_is_where_the_commit_removed_one
    assert_nil UNDO.call(["@@ -2 +1,0 @@"], ["@@ -1,0 +2 @@"], "ab", "aL")
  end
end
