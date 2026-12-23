# frozen_string_literal: true

require "test_helper"
require "support/changelog_clone_test_case"

class BuildCopCloneBesideUndoneTest < ChangelogCloneTestCase
  def test_tells_that_a_revert_it_made_undoes_the_commit
    culprit = entry_with_one_below
    revert_and_push(culprit)

    assert clone.undoes?(tip, culprit)
  end

  def test_tells_that_a_revert_a_person_made_the_same_way_undoes_the_commit
    culprit = entry_with_one_below
    trunk.push({ PATH => list("Old", "Later") }, reverting(culprit))

    assert clone.undoes?(tip, culprit)
  end

  def test_tells_that_a_revert_that_took_a_later_entry_too_doesnt_undo_the_commit
    culprit = entry_with_one_below
    trunk.push({ PATH => list("Old") }, reverting(culprit))

    refute clone.undoes?(tip, culprit)
  end
end
