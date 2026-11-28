# frozen_string_literal: true

require "test_helper"
require "support/fixtures"
require "tasks/doc_placement"

class DocPlacementTest < Minitest::Test
  # The fixtures end in .rb.txt so that the gate leaves them out of the
  # project's Ruby; the test copies them in as .rb files.
  FIXTURES = Fixtures.new("doc_placement")

  def test_finds_a_comment_directly_above_a_def
    assert_misplaced [4], "comment_above_def"
  end

  def test_finds_a_comment_directly_above_a_class
    assert_misplaced [3], "comment_above_class"
  end

  def test_finds_a_comment_directly_above_a_module
    assert_misplaced [3], "comment_above_module"
  end

  def test_finds_a_comment_directly_above_a_singleton_class
    assert_misplaced [4], "comment_above_singleton_class"
  end

  def test_finds_prose_among_spdx_snippet_comments
    assert_misplaced [8], "spdx_snippet_with_prose"
  end

  def test_allows_spdx_snippet_comments_and_comments_that_are_not_directly_above
    assert_misplaced [], "allowed"
  end

  def test_names_the_file_and_line_of_the_comment
    FIXTURES.as_ruby_files("comment_above_def") do |(path)|
      assert_equal "#{path}:4: RDoc would read this comment as the documentation of the definition below it. " \
                   "Write doc comments in the .rbs declarations in sig/.",
                   DocPlacement.new(path).misplaced.first.to_s
    end
  end

  private

  def assert_misplaced(lines, name)
    FIXTURES.as_ruby_files(name) { |(path)| assert_equal lines, DocPlacement.new(path).misplaced.map(&:line) }
  end
end
