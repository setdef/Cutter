# frozen_string_literal: true

require "test_helper"
require "support/winget_step_test_case"

class WinGetStepTokenTest < WinGetStepTestCase
  def test_asks_for_a_token = assert_includes(run_step(token: "").told, Cutter::WinGet::Token::MISSING)

  def test_refuses_the_token_of_another_account
    github.owned("kim")

    assert_includes run_step.told, "the token is one of kim, and .config/cutter.yml gives the account acme-bot"
    assert_empty writes
  end

  def test_asks_for_another_token_when_github_refuses_it
    stand_in.on("GET /user", {}, 401)

    assert_includes run_step.told, "GitHub refuses the token of the account that proposes the app: run " \
                                   "`cutter connect winget`"
  end

  def test_doesnt_blame_the_token_for_githubs_failure
    stand_in.on("GET /user", {}, 502)

    assert_includes run_step.told, "GitHub answered 502 to GET /user"
  end
end
