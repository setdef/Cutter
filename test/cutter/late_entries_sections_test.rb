# frozen_string_literal: true

require "test_helper"
require "support/late_entries_test_case"

class LateEntriesSectionsTest < LateEntriesTestCase
  def test_leaves_a_section_of_a_version_with_no_tag_alone
    recorded
    code([], { **RECORDED, "0.1.0" => [SENDS] })

    assert_equal [[], []], told_apart
  end

  def test_leaves_a_section_written_long_after_its_release_alone
    trunk.tag("v0.2.0")
    recorded
    code([], { **RECORDED, "0.2.0" => ["Written later."] })

    assert_equal [[], []], told_apart
  end

  def test_counts_nothing_again_once_a_release_listed_it
    recorded
    code(["Export."], REBASED)
    trunk.tag("v0.4.1")
    documentation([], { "0.4.1" => ["Export.", SENDS], **REBASED })

    assert_equal [[], []], told_apart
  end

  def test_leaves_a_dated_heading_in_a_comment_alone
    recorded
    code([], RECORDED)
    trunk.rewrite { "<!--\n## [0.4.0]\n\n### Fixed\n\n- #{SENDS}\n-->\n#{it}" }

    assert_equal [[], []], told_apart
  end

  def test_reads_a_section_dated_before_the_tag_at_its_release
    released([], RECORDED)
    code([], REBASED)

    assert_equal [[SENDS], []], told_apart
  end

  def test_compares_nothing_with_a_release_that_had_no_changelog
    trunk.rewrite { nil }
    recorded

    assert_equal [[], []], told_apart
  end
end
