# frozen_string_literal: true

require "test_helper"
require "cutter/carried_changelog"

class CarriedChangelogTest < Minitest::Test
  ROUNDS = Cutter::Entry.new("Fixed", "`invoice total` rounds half to even.")
  RELEASED = "## [1.0.3] - 2026-11-02\n\n### Fixed\n\n- `invoice export` quotes commas.\n"

  def initialize(name)
    super
    @entries = [ROUNDS]
  end

  def test_adds_a_heading_for_the_entries_to_an_empty_unreleased_section
    assert_equal "# Changelog\n\n## [Unreleased]\n\n### Fixed\n\n- `invoice total` rounds half to even.\n\n" \
                 "#{RELEASED}",
                 carried("# Changelog\n\n## [Unreleased]\n\n#{RELEASED}")
  end

  def test_adds_the_entries_after_those_under_their_heading
    assert_equal "## [Unreleased]\n\n### Fixed\n\n- `invoice due` counts weekends.\n" \
                 "- `invoice total` rounds half to even.\n\n#{RELEASED}",
                 carried("## [Unreleased]\n\n### Fixed\n\n- `invoice due` counts weekends.\n\n#{RELEASED}")
  end

  def test_puts_a_new_heading_in_keep_a_changelogs_order
    assert_equal "## [Unreleased]\n\n### Fixed\n\n- `invoice total` rounds half to even.\n\n### Security\n\n" \
                 "- `invoice send` hides the token.\n",
                 carried("## [Unreleased]\n\n### Security\n\n- `invoice send` hides the token.\n")
  end

  def test_keeps_an_entry_of_several_lines_and_the_files_line_endings
    @entries = [Cutter::Entry.new("Fixed", "`invoice total` rounds half to even,\n  as banks do.")]

    assert_equal "## [Unreleased]\r\n\r\n### Fixed\r\n\r\n- `invoice total` rounds half to even,\r\n  as banks do.\r\n",
                 carried("## [Unreleased]\r\n")
  end

  def test_leaves_a_heading_inside_a_comment_alone
    assert_equal "## [Unreleased]\n\n<!--\n### Fixed\n-->\n\n### Fixed\n\n- `invoice total` rounds half to even.\n",
                 carried("## [Unreleased]\n\n<!--\n### Fixed\n-->\n")
  end

  def test_has_a_problem_without_an_unreleased_section
    assert_equal "has no ## [Unreleased] heading", changelog(RELEASED).problem
  end

  def test_has_no_problem_with_an_unreleased_section
    assert_nil changelog("## [Unreleased]\n").problem
  end

  private

  def changelog(text) = Cutter::CarriedChangelog.new(text, Cutter::Changes.new(@entries))

  def carried(text) = changelog(text).to_s
end
