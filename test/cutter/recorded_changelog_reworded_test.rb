# frozen_string_literal: true

require "test_helper"
require "support/record_test_case"

class RecordedChangelogRewordedTest < RecordTestCase
  PIN = "### Changed\n\n- acme/tools 0.22.12, from 0.21.0.\n"
  MOVED = PIN.sub("0.22.12", "0.22.13")
  WARNS = "### Changed\n\n- `invoice send` writes its warnings to standard error.\n"
  STOPS = "### Changed\n\n- Ctrl-C stops `invoice send` and exits with 130.\n"

  def test_takes_away_an_entry_that_a_commit_of_documentation_reworded_after_the_tagged_commit
    changed("CHANGELOG.md", "docs/total.md")
    changelog = "## [Unreleased]\n\n#{RecordTestCase::TAGGED.lines.drop(2).join.sub('it kept', '0.3.2 kept')}"

    assert recorded(changelog).to_s.start_with?("## [Unreleased]\n\n#{SECTION}\n")
  end

  def test_leaves_under_unreleased_an_entry_that_a_commit_changed_with_what_it_describes
    # As v0.4.0 of outfit-rb/builds was recorded after a commit moved a pin
    # again and changed its entry to say so.
    changed("CHANGELOG.md", ".github/workflows/ci.yml")
    tagged("## [Unreleased]\n\n#{PIN}")

    assert left?(MOVED)
  end

  def test_leaves_under_unreleased_an_entry_written_where_a_revert_took_a_released_one_out
    # As v0.1.1 of setdef/RDoculous was recorded.
    tagged("## [Unreleased]\n\n#{WARNS}")

    assert left?(STOPS)
  end
end
