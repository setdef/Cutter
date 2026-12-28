# frozen_string_literal: true

require "test_helper"
require "support/rubygems_connect_test_case"

class ConnectRubyGemsTest < RubyGemsConnectTestCase
  PLAN = <<~TEXT
    cutter connect rubygems will, for acme/invoice and its workflow ci.yml:
      environment rubygems  make it, for runs of trunk, release/*, v* alone
      invoice               create it with invoice-0.1.0.gem, and have RubyGems.org trust Cutter's rubygems.yml in this repository
  TEXT

  def test_creates_the_gem_then_trusts_the_workflow
    assert_equal [0, [ConnectedSite::KEY, ConnectedSite::PUSH, ConnectedSite::TRUST]], [connect.status, site.posts]
  end

  def test_says_what_it_will_do
    assert_operator connect.out, :start_with?, PLAN
  end

  def test_says_what_holds_then
    assert_equal "RubyGems.org has 0.1.0, and trusts Cutter's rubygems.yml in this repository", connect.said
  end

  def test_sends_github_no_token
    connect("--dry-run")

    assert_empty(site.requests.select { it.headers.key?("authorization") })
  end

  def test_shows_the_plan_and_changes_nothing_with_dry_run
    run = connect("--dry-run", input: StringIO.new)

    assert_equal [0, true, []], [run.status, run.out.start_with?(PLAN), site.posts]
  end
end
