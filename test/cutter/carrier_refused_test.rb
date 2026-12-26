# frozen_string_literal: true

require "test_helper"
require "support/carrier_test_case"

class CarrierRefusedTest < CarrierTestCase
  TITLE = "`release/1.0` can't take carried fixes, and they wait for you"

  def test_files_the_lines_issue_when_a_rule_of_github_refuses_the_push
    clone_with(fixes: [ROUNDS], push: :refused)

    assert_equal [[TITLE], []], [outcome.concerns.map(&:title), outcome.cleared]
    assert_equal "::warning::GitHub refused the push to release/1.0: [remote rejected] (protected branch hook " \
                 "declined), so Cutter carried no fix onto release/1.0.\n", said.first
    assert_empty github.requests
  end

  def test_files_the_lines_issue_when_github_refuses_the_token_a_push
    clone_with(fixes: [ROUNDS], push: :denied)

    assert_equal [TITLE], outcome.concerns.map(&:title)
  end

  def test_warns_alone_when_another_push_came_first
    clone_with(fixes: [ROUNDS], push: :raced)

    assert_empty outcome.concerns
  end

  def test_warns_alone_when_the_push_failed_with_no_refusal
    clone_with(fixes: [ROUNDS], push: :failed)

    assert_equal ["::warning::git push failed; a later run carries the fixes onto release/1.0\n", []],
                 [said.first, outcome.concerns]
  end
end
