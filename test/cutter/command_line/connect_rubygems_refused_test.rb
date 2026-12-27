# frozen_string_literal: true

require "test_helper"
require "support/rubygems_connect_test_case"

class ConnectRubyGemsRefusedTest < RubyGemsConnectTestCase
  def test_trusts_nothing_after_a_push_that_failed
    site.says(ConnectedSite::PUSH, 403, "You do not have permission to push to this gem.")
    run = connect

    assert_equal [1, "RubyGems.org answered 403 to #{ConnectedSite::PUSH}: You do not have permission to push to " \
                     "this gem."], [run.status, run.said]
    refute_includes site.posts, ConnectedSite::TRUST
  end

  def test_says_why_rubygems_doesnt_trust_the_workflow
    site.says(ConnectedSite::TRUST, 422, "Too long.")

    assert_equal "RubyGems.org answered 422 to #{ConnectedSite::TRUST}: Too long.", connect.said
  end

  def test_says_to_run_it_again_after_a_problem
    site.says(ConnectedSite::TRUST, 422, "Too long.")

    assert_includes connect.out, "then run cutter connect rubygems again"
  end
end
