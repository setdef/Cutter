# frozen_string_literal: true

require "test_helper"
require "support/clone_test_case"

class BuildCopCloneTest < CloneTestCase
  BOT = "<github-actions[bot]> <41898282+github-actions[bot]@users.noreply.github.com>"

  def test_is_of_the_branch_it_was_made_for
    assert_equal "trunk", clone.branch
  end

  def test_pushes_the_revert_of_the_tip_as_github_actions
    pushed = [clone.revert(tip, MESSAGE), clone.push]

    assert_equal [[], nil, "revert: feat: writes CSV #{BOT}"], [*pushed, trunk.log.first]
  end

  def test_reverts_the_commit_with_its_change_undone
    revert_and_push(tip)

    assert_equal "csv = true\n", trunk.file("lib/invoice.rb")
  end

  def test_reverts_a_commit_behind_the_tip
    culprit = tip
    trunk.push({ "README.md" => "# Invoice, in CSV\n" }, "docs: say it reads CSV")
    revert_and_push(culprit)

    assert_equal ["csv = true\n", "# Invoice, in CSV\n"], [trunk.file("lib/invoice.rb"), trunk.file("README.md")]
  end

  private

  def revert_and_push(commit)
    clone.revert(commit, MESSAGE)
    clone.push
  end
end
