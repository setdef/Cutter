# frozen_string_literal: true

require "test_helper"
require "tasks/doc_placement"

class DocPlacementTest < Minitest::Test
  FIXTURES = File.expand_path("../fixtures/doc_placement", __dir__)

  def test_finds_a_comment_directly_above_a_def
    assert_equal [4], misplaced_lines("comment_above_def.rb")
  end

  def test_finds_a_comment_directly_above_a_class
    assert_equal [3], misplaced_lines("comment_above_class.rb")
  end

  def test_finds_a_comment_directly_above_a_module
    assert_equal [3], misplaced_lines("comment_above_module.rb")
  end

  def test_finds_a_comment_directly_above_a_singleton_class
    assert_equal [4], misplaced_lines("comment_above_singleton_class.rb")
  end

  def test_finds_prose_among_spdx_snippet_comments
    assert_equal [8], misplaced_lines("spdx_snippet_with_prose.rb")
  end

  def test_allows_spdx_snippet_comments_and_comments_that_are_not_directly_above
    assert_empty misplaced_lines("allowed.rb")
  end

  def test_names_the_file_and_line_of_the_comment
    path = fixture("comment_above_def.rb")

    assert_equal "#{path}:4: RDoc would read this comment as the documentation of the definition below it. " \
                 "Write doc comments in the .rbs declarations in sig/.",
                 DocPlacement.new(path).misplaced.first.to_s
  end

  private

  def fixture(name) = File.join(FIXTURES, name)

  def misplaced_lines(name) = DocPlacement.new(fixture(name)).misplaced.map(&:line)
end
