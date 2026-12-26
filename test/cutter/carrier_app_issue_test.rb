# frozen_string_literal: true

require "test_helper"
require "support/carrier_test_case"

class CarrierAppIssueTest < CarrierTestCase
  TITLE = "`release/1.0` needs a GitHub App, and fixes wait for it"

  def test_leaves_an_issue_for_a_line_it_can_push_to_only_with_an_app
    hold(differing: true)

    assert_equal [[TITLE], []], [outcome.concerns.map(&:title), outcome.cleared]
  end

  def test_leaves_an_issue_for_a_line_whose_app_cant_be_used
    @github = Class.new(FakeLines) { def app_problem = "the carry step got no app-private-key secret" }
                   .new(differing: true, apps: [:app])

    assert_equal [[TITLE], []], [outcome.concerns.map(&:title), outcome.cleared]
    assert_empty clones.clone.pushes
  end
end
