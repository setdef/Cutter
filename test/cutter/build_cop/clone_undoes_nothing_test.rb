# frozen_string_literal: true

require "test_helper"
require "support/clone_test_case"

class BuildCopCloneUndoesNothingTest < CloneTestCase
  def test_tells_that_a_commit_that_only_names_the_commit_doesnt_undo_it
    culprit = tip
    trunk.push({ "README.md" => "# Invoice, in CSV\n" }, "docs: say it reads CSV\n\nThis reverts commit #{culprit}.\n")

    refute clone.undoes?(tip, culprit)
  end

  def test_tells_that_a_revert_of_part_of_the_change_doesnt_undo_the_commit
    trunk.push({ "lib/invoice.rb" => "csv = 1\n", "README.md" => "# Invoice, in TSV\n" }, "feat: writes TSV")
    culprit = tip
    trunk.push({ "lib/invoice.rb" => "csv = false\n" }, "revert: feat: writes TSV\n\nThis reverts commit #{culprit}.\n")

    refute clone.undoes?(tip, culprit)
  end

  def test_tells_that_a_revert_whose_conflicts_a_person_resolved_doesnt_undo_the_commit
    culprit = tip
    trunk.push({ "lib/invoice.rb" => "csv = :sometimes\n" }, "feat: writes CSV sometimes")
    trunk.push({ "lib/invoice.rb" => "csv = true\n" }, "revert: feat: writes CSV\n\nThis reverts commit #{culprit}.\n")

    refute clone.undoes?(tip, culprit)
  end

  def test_tells_that_a_commit_doesnt_undo_one_the_remote_lacks
    refute clone.undoes?(tip, "f" * 40)
  end

  def test_tells_that_a_commit_doesnt_undo_one_with_no_parent
    refute clone.undoes?(tip, trunk.shas.last)
  end
end
