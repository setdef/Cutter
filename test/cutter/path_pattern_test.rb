# frozen_string_literal: true

require "test_helper"
require "cutter/path_pattern"

class PathPatternTest < Minitest::Test
  PATHS = ["README.md", "docs/a.md", "docs/how-to/b.md", "docs/.drafts/.c.md", "docs/[x]?.md", "docs/x1.md",
           "src/a.rb"].freeze

  def test_takes_a_star_for_the_name_of_one_file_or_folder
    assert_equal ["docs/a.md", "docs/[x]?.md", "docs/x1.md"], Cutter::PathPattern.new("docs/*.md").in(PATHS)
    assert_equal ["docs/a.md", "src/a.rb"], Cutter::PathPattern.new("*/a.*").in(PATHS)
  end

  def test_takes_two_stars_for_any_number_of_folders
    assert_equal PATHS.grep(/md\z/), Cutter::PathPattern.new("**/*.md").in(PATHS)
    assert_equal ["docs/how-to/b.md"], Cutter::PathPattern.new("docs/**/b.md").in(PATHS)
  end

  def test_takes_two_stars_at_the_end_for_every_file_below
    assert_equal PATHS.grep(/\Adocs/), Cutter::PathPattern.new("docs/**").in(PATHS)
    assert_equal PATHS, Cutter::PathPattern.new("**").in(PATHS)
  end

  def test_takes_every_other_character_for_itself
    assert_equal ["docs/[x]?.md"], Cutter::PathPattern.new("docs/[x]?.md").in(PATHS)
    assert_empty Cutter::PathPattern.new("docs/{a,x1}.md").in(PATHS)
    assert_empty Cutter::PathPattern.new("docs/\\a.md").in(PATHS)
  end
end
