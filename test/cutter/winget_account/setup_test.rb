# frozen_string_literal: true

require "test_helper"
require "support/connect_winget_test_case"

class WinGetAccountSetupTest < ConnectWinGetTestCase
  def test_keeps_the_token_as_a_secret_of_the_environment
    connect

    assert_equal [0, "a-token"], [status, given]
    assert_includes out, "WINGET_TOKEN: it holds a token of acme-bot\n"
  end

  def test_limits_the_runs_that_can_read_it
    { "api --method GET repos/acme/invoice/environments/winget" => "gh: Not Found (HTTP 404)",
      WinGetOwner::HELD => "failed to get secrets: HTTP 404: Not Found" }.each { |words, said| owner.hub.fail(words, said) }
    connect

    assert_equal [0, 3], [status, asked.grep(/deployment-branch-policies/).size]
  end

  def test_stores_no_token_in_an_environment_that_every_branch_can_use
    hub = owner.hub
    hub.say("api --method GET repos/acme/invoice/environments/winget",
            '{"deployment_branch_policy":null,"protection_rules":[]}')
    hub.fail("api --method PUT repos/acme/invoice/environments/winget --input -", "gh: Oops (HTTP 500)")
    connect

    refute_includes asked, WinGetOwner::SET
  end

  def test_never_shows_the_token
    connect

    assert_empty([out, err, *asked].select { it.include?("a-token") })
  end

  def test_says_what_only_a_person_can_do_next
    connect

    assert_includes out, "Microsoft's bot then asks acme-bot there to agree to its Contributor License Agreement"
  end
end
