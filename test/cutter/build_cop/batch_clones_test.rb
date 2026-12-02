# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "support/fails_after"

class BuildCopBatchClonesTest < BuildCopTestCase
  include FailsAfter

  FIRST = commit("reads TSV")
  UNDONE = commit("revert", "revert: feat: reads TSV\n\nThis reverts commit #{FIRST.sha}.\n")

  def test_judges_which_commits_revert_which_in_a_clone_apart_from_the_one_that_reverts
    fail_after(FIRST, UNDONE, BROKE)
    decision

    roles = clones.made.map { [it.asked.any?, it.events.any?] }

    assert_equal [[true, false], [false, true]], roles
  end
end
