# frozen_string_literal: true

require "test_helper"
require "support/connect_recipes_test_case"

class RecipesSetupAgainTest < ConnectRecipesTestCase
  TITLED = '[{"id":3,"title":"Cutter, for the releases of acme/invoice","read_only":%s},{"id":4,"title":"else"}]'
  RENEWED = [ConnectedOwner::ADD, ConnectedOwner::SET, "api --method DELETE #{ConnectedOwner::KEYS}/3"].freeze

  def test_leaves_an_environment_and_a_key_that_are_there
    there(TITLED % false, '[{"name":"OTHER"},{"name":"HOMEBREW_TAP_KEY"}]')

    assert_empty changes
  end

  def test_makes_a_new_key_when_the_secret_is_gone_and_takes_the_old_one_away
    there(TITLED % false, "[]")

    assert_equal RENEWED, changes
  end

  def test_makes_a_new_key_for_one_that_may_only_read
    there(TITLED % true, '[{"name":"HOMEBREW_TAP_KEY"}]')

    assert_equal RENEWED, changes
  end

  def test_leaves_no_key_whose_other_half_it_couldnt_store
    hub.fail(ConnectedOwner::SET, "gh: Forbidden (HTTP 403)")
    connect

    assert_equal [1, "api --method DELETE #{ConnectedOwner::KEYS}/7"], [status, changes.last]
    assert_includes out, "HOMEBREW_TAP_KEY: gh: Forbidden (HTTP 403)\n"
  end

  def test_keeps_the_secret_in_the_repository_for_a_job_with_no_environment
    connect(files: { WORKFLOW => JOB.sub(/^ +environment: homebrew\n/, "") })

    assert_equal ConnectedOwner::SET.sub(" --env homebrew", ""), changes.last
  end

  private

  def there(keys, secrets)
    hub.say(ConnectedOwner::LIST, keys)
    hub.say(ConnectedOwner::HELD, secrets)
    hub.say("api --method GET repos/acme/invoice/environments/homebrew",
            '{"deployment_branch_policy":{"protected_branches":false,"custom_branch_policies":true}}')
    connect
  end

  def changes = hub.asked.grep(/POST|PUT|DELETE|secret set/).grep_v(/contents/)
end
