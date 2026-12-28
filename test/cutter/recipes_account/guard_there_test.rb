# frozen_string_literal: true

require "test_helper"
require "support/guard_test_case"

class RecipesGuardThereTest < GuardTestCase
  def test_limits_one_that_every_branch_can_use
    there(protection_rules: [])

    assert_nil problem
    assert_equal [OWN, true], [sent(PUT).fetch("deployment_branch_policy"), stored?]
  end

  def test_keeps_what_a_run_waits_for
    reviewer = { type: "User", reviewer: { id: 9, login: "ada" } }
    there(protection_rules: [{ type: "wait_timer", wait_timer: 30 },
                             { type: "required_reviewers", prevent_self_review: true, reviewers: [reviewer] },
                             { type: "branch_policy" }])
    problem

    assert_equal [30, true, [{ "type" => "User", "id" => 9 }]],
                 sent(PUT).values_at("wait_timer", "prevent_self_review", "reviewers")
  end

  def test_leaves_the_branch_rules_that_a_person_gave_it
    there(deployment_branch_policy: { protected_branches: false, custom_branch_policies: true })

    assert_nil problem
    assert_equal [[], true], [changes, stored?]
  end
end
