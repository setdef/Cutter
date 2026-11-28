# frozen_string_literal: true

require "test_helper"
require "support/checkout_test_case"

class CheckoutPushTest < CheckoutTestCase
  BOT = "<github-actions[bot]> <41898282+github-actions[bot]@users.noreply.github.com>"

  def test_lists_each_file_it_changed_or_added
    checkout.write("README.md", "# Changed\n")
    File.write(path("VERSION"), "0.4.0\n")

    assert_equal %w[README.md VERSION], checkout.stage.sort
  end

  def test_pushes_a_commit_by_github_actions_to_trunk
    commit_change

    assert_nil checkout.push.problem
    assert_equal "chore: record v0.4.0 in the changelog #{BOT}", trunk.log.first
  end

  def test_loses_the_race_to_a_push_made_since_its_fetch
    trunk.push("VERSION" => "0.3.3\n")
    commit_change

    assert_equal Cutter::PushAnswer::RACED, checkout.push.problem
  end
end
