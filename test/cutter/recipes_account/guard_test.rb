# frozen_string_literal: true

require "test_helper"
require "json"
require "support/connect_recipes_test_case"

class RecipesGuardTest < ConnectRecipesTestCase
  ENVIRONMENT = "repos/acme/invoice/environments/homebrew"
  RULE = "api --method POST #{ENVIRONMENT}/deployment-branch-policies --input -".freeze

  def setup
    super
    hub.fail("api --method GET #{ENVIRONMENT}", "gh: Not Found (HTTP 404)")
  end

  def test_makes_an_environment_that_takes_runs_by_rules
    connect

    assert_equal({ "deployment_branch_policy" => { "protected_branches" => false, "custom_branch_policies" => true } },
                 JSON.parse(hub.given("api --method PUT #{ENVIRONMENT} --input -")))
    assert_equal({ "name" => "v*", "type" => "tag" }, JSON.parse(hub.given(RULE)))
  end

  def test_leaves_no_environment_with_half_of_its_rules
    hub.fail(RULE, "gh: Oops (HTTP 500)")
    connect

    assert_includes out, "environment homebrew: gh: Oops (HTTP 500)\n"
    assert_includes hub.asked, "api --method DELETE #{ENVIRONMENT}"
  end
end
