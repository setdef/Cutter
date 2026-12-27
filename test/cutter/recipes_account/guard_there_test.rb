# frozen_string_literal: true

require "test_helper"
require "json"
require "support/connect_recipes_test_case"

class RecipesGuardThereTest < ConnectRecipesTestCase
  ENVIRONMENT = "api --method GET repos/acme/invoice/environments/homebrew"
  CHANGES = %r{(PUT|POST|DELETE) repos/acme/invoice/environments}
  RULE = "api --method POST repos/acme/invoice/environments/homebrew/deployment-branch-policies --input -"
  PUT = "api --method PUT repos/acme/invoice/environments/homebrew --input -"

  def test_limits_one_that_every_branch_can_use
    there(protection_rules: [])
    connect
    asked = hub.asked

    assert_equal({ "deployment_branch_policy" => { "protected_branches" => false, "custom_branch_policies" => true } },
                 JSON.parse(hub.given(PUT)))
    assert_operator asked.index(RULE), :<, asked.index(ConnectedOwner::SET)
  end

  def test_keeps_what_a_run_waits_for
    reviewer = { type: "User", reviewer: { id: 9, login: "ada" } }
    there(protection_rules: [{ type: "wait_timer", wait_timer: 30 },
                             { type: "required_reviewers", prevent_self_review: true, reviewers: [reviewer] },
                             { type: "branch_policy" }])
    connect

    assert_equal [30, true, [{ "type" => "User", "id" => 9 }]],
                 JSON.parse(hub.given(PUT)).values_at("wait_timer", "prevent_self_review", "reviewers")
  end

  def test_leaves_the_branch_rules_that_a_person_gave_it
    there(deployment_branch_policy: { protected_branches: false, custom_branch_policies: true })
    connect
    asked = hub.asked

    assert_empty asked.grep(CHANGES)
    assert_includes asked, ConnectedOwner::SET
  end

  private

  def there(**environment)
    hub.say(ENVIRONMENT, JSON.generate({ deployment_branch_policy: nil, **environment }))
  end
end
