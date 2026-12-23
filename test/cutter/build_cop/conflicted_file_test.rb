# frozen_string_literal: true

require "test_helper"
require "cutter/build_cop/conflicted_file"

class BuildCopConflictedFileTest < Minitest::Test
  # The entry of a file whose versions git lists, each as its mode, blob, and
  # stage. It reads no blobs, so it answers only for a file the list rules out.
  ENTRY = ->(*versions) { Cutter::BuildCop::ConflictedFile.new(nil, "CHANGELOG.md", versions).entry }

  def test_undoes_nothing_in_a_file_whose_mode_the_commit_changed
    assert_nil ENTRY.call(%w[100755 a 1], %w[100755 b 2], %w[100644 c 3])
  end

  def test_undoes_nothing_in_a_file_the_commit_deleted_and_a_later_one_made_again
    assert_nil ENTRY.call(%w[100644 b 2], %w[100644 c 3])
  end
end
