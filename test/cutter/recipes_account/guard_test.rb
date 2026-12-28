# frozen_string_literal: true

require "test_helper"
require "support/guard_test_case"

class RecipesGuardTest < GuardTestCase
  def setup
    super
    hub.fail(STATE, "gh: Not Found (HTTP 404)")
  end

  def test_makes_an_environment_that_takes_runs_by_rules
    assert_nil problem
    assert_equal({ "deployment_branch_policy" => OWN }, sent(PUT))
    assert_equal [{ "name" => "v*", "type" => "tag" }, 3], [sent(RULE), changes.count(RULE)]
  end

  def test_says_which_runs_it_is_for
    assert_equal(["environment npm", "make it, for runs of trunk, release/*, v* alone"],
                 guard.task(RULES).then { [it.package, it.todo] })
  end

  def test_leaves_no_environment_with_half_of_its_rules
    hub.fail(RULE, "gh: Oops (HTTP 500)")

    assert_equal "gh: Oops (HTTP 500)", problem
    assert_equal "api --method DELETE #{ENVIRONMENT}", changes.last
  end
end
