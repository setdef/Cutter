# frozen_string_literal: true

require "test_helper"
require "support/build_cop_test_case"
require "cutter/build_cop/reverts"

class BuildCopRevertsCloneTest < BuildCopTestCase
  MESSAGE = "revert: feat: writes CSV\n\nThis reverts commit #{BROKE.sha}.\n".freeze
  REVERT = commit("revert", MESSAGE)
  AGAIN = commit("again", MESSAGE)

  def test_asks_for_no_clone_until_a_line_holds_the_sha_of_the_commit_it_judges
    reverts.of?(REVERT, PASSED)
    reverts.of?(BROKE, PASSED)

    assert_empty clones.made
  end

  def test_asks_for_one_clone_of_the_branch_however_many_pairs_it_judges
    reverts.of?(REVERT, BROKE)
    reverts.of?(AGAIN, BROKE)

    assert_equal ["trunk"], clones.made.map(&:branch)
  end

  private

  def reverts = @reverts ||= Cutter::BuildCop::Reverts.new(clones, "trunk")
end
