# frozen_string_literal: true

require "test_helper"
require "support/changelog_clone_test_case"

class BuildCopCloneBesideTest < ChangelogCloneTestCase
  # Lines in ISO 8859-1, which aren't UTF-8.
  OLD = "café\n".encode("ISO-8859-1").b.freeze
  CULPRIT = "naïf\n".encode("ISO-8859-1").b.freeze
  LATER = "déjà\n".encode("ISO-8859-1").b.freeze

  def test_reverts_a_commit_whose_entry_has_a_later_one_below_it
    change({ PATH => list("Old") })
    culprit = change({ PATH => list("Old", "Culprit"), "lib/invoice.rb" => "csv = :broken\n" })
    change({ PATH => list("Old", "Culprit", "Later") })

    assert_equal [[], list("Old", "Later"), "csv = false\n"],
                 [revert_and_push(culprit), trunk.file(PATH), trunk.file("lib/invoice.rb")]
  end

  def test_reverts_a_commit_with_such_lines_in_two_files
    in_both("Old")
    culprit = in_both("Old", "Culprit")
    in_both("Old", "Culprit", "Later")
    revert_and_push(culprit)

    assert_equal [list("Old", "Later")] * 2, [trunk.file(PATH), trunk.file("docs/pins.md")]
  end

  def test_keeps_every_byte_of_the_other_lines
    change({ PATH => OLD })
    culprit = change({ PATH => [OLD, CULPRIT].join })
    change({ PATH => [OLD, CULPRIT, LATER].join })
    revert_and_push(culprit)

    assert_equal [OLD, LATER].join, trunk.file(PATH).b
  end

  private

  def in_both(*)
    text = list(*)
    change({ PATH => text, "docs/pins.md" => text })
  end
end
