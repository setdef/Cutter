# frozen_string_literal: true

require "test_helper"
require "support/line_clone_test_case"

class LineCloneRewordedTest < LineCloneTestCase
  REWORDED = ROUNDS.sub("rounds half", "rounds halves")
  WEEKENDS = "- `invoice due` counts weekends.\n"

  def test_lists_no_commit_that_only_rewords_a_fixed_entry
    trunk.push({ "CHANGELOG.md" => changelog(ROUNDS, RELEASED) }, "fix: round half to even")
    trunk.push({ "CHANGELOG.md" => changelog(REWORDED, RELEASED) }, "docs(changelog): reword the entry")

    assert_equal ["`invoice total` rounds half to even."], texts(release("1.1.0"))
  end

  def test_lists_the_entries_a_fix_adds_apart_from_one_it_rewords
    trunk.push({ "CHANGELOG.md" => changelog(EXPORTS, RELEASED) }, "feat: export CSV")
    trunk.push({ "CHANGELOG.md" => changelog("### Fixed\n\n#{WEEKENDS}", EXPORTS.sub("writes CSV", "writes a file"),
                                             RELEASED) }, "fix: count weekends, and reword the export entry")

    assert_equal ["`invoice due` counts weekends."], texts(release("1.1.0"))
  end

  def test_lists_no_commit_that_adds_a_fixed_entry_beside_one_it_rewords
    trunk.push({ "CHANGELOG.md" => changelog(ROUNDS, RELEASED) }, "fix: round half to even")
    trunk.push({ "CHANGELOG.md" => changelog("#{REWORDED}#{WEEKENDS}", RELEASED) }, "fix: count weekends, reword above")

    assert_equal ["`invoice total` rounds half to even."], texts(release("1.1.0"))
  end

  private

  def texts(released) = clone.fixes(released).flat_map { |fix| fix.changes.map(&:text) }
end
