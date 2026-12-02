# frozen_string_literal: true

require "test_helper"
require "support/clone_test_case"

class BuildCopCloneUndoesTest < CloneTestCase
  # The first bytes of a PNG image, and a last byte that differs.
  LOGO = [0x89, 0x50, 0x4e, 0x47, 0x00, 0x01].pack("C*")
  NEW_LOGO = [0x89, 0x50, 0x4e, 0x47, 0x00, 0x02].pack("C*")

  def test_tells_that_a_revert_git_made_undoes_the_commit
    culprit = tip
    trunk.revert(culprit)

    assert clone.undoes?(tip, culprit)
  end

  def test_tells_that_a_revert_whose_message_a_person_edited_undoes_the_commit
    culprit = tip
    trunk.revert(culprit, "revert: feat: writes CSV\n\nIt broke the export.\n\nThis reverts commit #{culprit}.\n")

    assert clone.undoes?(tip, culprit)
  end

  def test_tells_that_a_revert_made_after_other_changes_to_the_same_file_undoes_the_commit
    trunk.push({ "lib/rates.rb" => "a = 1\nb = 2\nc = 3\nd = 4\n" })
    culprit = revert_after({ "lib/rates.rb" => "a = 1\nb = 20\nc = 3\nd = 4\n" },
                           { "lib/rates.rb" => "a = 1\nb = 20\nc = 3\nd = 40\n", "README.md" => "# Rates\n" })

    assert clone.undoes?(tip, culprit)
  end

  def test_tells_that_a_revert_of_a_change_to_a_binary_file_undoes_the_commit
    trunk.push({ "logo.png" => LOGO })
    culprit = revert_after({ "logo.png" => NEW_LOGO })

    assert clone.undoes?(tip, culprit)
  end

  private

  def revert_after(change, *later)
    culprit = pushed(change)
    later.each { trunk.push(it) }
    trunk.revert(culprit)
    culprit
  end

  def pushed(change) = trunk.push(change).then { tip }
end
