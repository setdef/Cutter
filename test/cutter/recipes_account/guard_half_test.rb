# frozen_string_literal: true

require "test_helper"
require "json"
require "support/connect_recipes_test_case"

class RecipesGuardHalfTest < ConnectRecipesTestCase
  ENVIRONMENT = "repos/acme/invoice/environments/homebrew"
  POLICIES = "#{ENVIRONMENT}/deployment-branch-policies".freeze
  RULE = "api --method POST #{POLICIES} --input -".freeze

  def setup
    super
    # Every branch can use the environment, and GitHub refuses its last rule.
    hub.say("api --method GET #{ENVIRONMENT}", '{"deployment_branch_policy":null}')
    hub.say(RULE, '{"id":5}')
    hub.refuse(RULE, '"tag"')
  end

  def test_takes_back_what_it_did_to_it
    connect

    assert_equal ["api --method DELETE #{POLICIES}/5"] * 2, hub.asked.grep(/DELETE .*environments/)
    assert_nil JSON.parse(hub.given("api --method PUT #{ENVIRONMENT} --input -")).fetch("deployment_branch_policy")
  end

  def test_stores_nothing_there
    connect

    refute_includes hub.asked, ConnectedOwner::SET
    assert_includes out, "HOMEBREW_TAP_KEY: not stored, since the environment homebrew isn't limited to some branches"
  end
end
