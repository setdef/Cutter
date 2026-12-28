# frozen_string_literal: true

require "test_helper"
require "support/carrier_test_case"

class CarrierAppRefusedTest < CarrierTestCase
  TOKENS = "POST /app/installations/1/access_tokens"

  def test_files_the_lines_issue_when_github_refuses_the_apps_token
    hold_app(Cutter::GitHub::Error.answered(TOKENS, 404))

    assert_equal ["`release/1.0` can't take carried fixes, and they wait for you"], outcome.concerns.map(&:title)
  end

  def test_warns_alone_when_github_fails_the_apps_token
    hold_app(Cutter::GitHub::Error.answered(TOKENS, 502))

    assert_empty outcome.concerns
  end

  def test_warns_alone_when_a_rate_limit_stops_the_apps_token
    hold_app(Cutter::GitHub::Limited.answered(TOKENS, 403))

    assert_empty outcome.concerns
  end

  private

  def hold_app(refusal)
    @github = Class.new(FakeLines) { define_method(:app_credentials) { raise refusal } }
                   .new(differing: true, apps: [:app])
    clone_with(fixes: [ROUNDS], push: :workflows)
  end
end
