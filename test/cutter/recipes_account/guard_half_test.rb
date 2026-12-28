# frozen_string_literal: true

require "test_helper"
require "support/guard_test_case"

class RecipesGuardHalfTest < GuardTestCase
  def setup
    super
    # Every branch can use the environment, and GitHub refuses its last rule.
    there
    hub.say(RULE, '{"id":5}')
    hub.refuse(RULE, '"tag"')
  end

  def test_takes_back_what_it_did_to_it
    problem

    assert_equal ["api --method DELETE #{ENVIRONMENT}/deployment-branch-policies/5"] * 2, hub.asked.grep(/DELETE/)
    assert_nil sent(PUT).fetch("deployment_branch_policy")
  end

  def test_takes_no_secret_there
    problem

    refute_predicate self, :stored?
  end
end
