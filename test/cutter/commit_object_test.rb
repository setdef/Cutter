# frozen_string_literal: true

require "test_helper"
require "cutter/commit_object"

class CommitObjectTest < Minitest::Test
  PARENT = "3e1d2c4#{'0' * 33}".freeze
  WRITTEN = Cutter::CommitObject.new("4f2a9c1", "chore: write v0.4.0 into the version files\n\nWhy.\n", [PARENT])
  ORPHAN = Cutter::CommitObject.new("4f2a9c1", "chore: record v0.4.0 in the changelog", [])

  def test_reads_the_subject_from_the_messages_first_line
    assert_equal ["v0.4.0"], WRITTEN.cutter.written_tags
  end

  def test_gives_its_one_parent
    assert_equal PARENT, WRITTEN.parent
  end

  def test_gives_no_parent_of_a_commit_with_none
    assert_nil ORPHAN.parent
  end
end
