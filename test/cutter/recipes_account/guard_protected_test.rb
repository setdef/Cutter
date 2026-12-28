# frozen_string_literal: true

require "test_helper"
require "support/guard_test_case"

class RecipesGuardProtectedTest < GuardTestCase
  PROTECTION = "api --method GET repos/acme/invoice/branches/trunk/protection"
  NONE = "it takes runs of protected branches alone, which lets every branch in while no branch has a branch " \
         "protection rule, and GitHub shows none for trunk; add one for trunk"

  def setup
    super
    there(deployment_branch_policy: { protected_branches: true, custom_branch_policies: false })
  end

  def test_takes_a_secret_where_a_branch_protection_rule_keeps_branches_out
    assert_nil problem
    assert_equal [true, []], [stored?, changes]
  end

  def test_takes_none_and_changes_nothing_where_github_shows_no_rule
    hub.fail(PROTECTION, "gh: Branch not protected (HTTP 404)")

    assert_includes problem, NONE
    assert_equal [false, []], [stored?, changes]
  end
end
