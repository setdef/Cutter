# frozen_string_literal: true

require "test_helper"
require "support/connect_recipes_test_case"

class RecipesGuardProtectedTest < ConnectRecipesTestCase
  ENVIRONMENT = "repos/acme/invoice/environments/homebrew"
  PROTECTION = "api --method GET repos/acme/invoice/branches/trunk/protection"
  CHANGES = %r{(PUT|POST|DELETE) repos/acme/invoice/environments}
  NONE = "environment homebrew: it takes runs of protected branches alone, which lets every branch in while no " \
         "branch has a branch protection rule, and GitHub shows none for trunk; add one for trunk"

  def setup
    super
    hub.say("api --method GET #{ENVIRONMENT}",
            '{"deployment_branch_policy":{"protected_branches":true,"custom_branch_policies":false}}')
  end

  def test_stores_where_a_branch_protection_rule_keeps_branches_out
    connect

    asked = hub.asked

    assert_includes asked, ConnectedOwner::SET
    assert_empty asked.grep(CHANGES)
  end

  def test_stores_nothing_where_github_shows_no_rule
    hub.fail(PROTECTION, "gh: Branch not protected (HTTP 404)")
    connect

    refute_includes hub.asked, ConnectedOwner::SET
    assert_includes out, NONE
  end

  def test_keeps_the_setting_that_a_person_chose
    hub.fail(PROTECTION, "gh: Branch not protected (HTTP 404)")
    connect

    assert_empty hub.asked.grep(CHANGES)
  end
end
