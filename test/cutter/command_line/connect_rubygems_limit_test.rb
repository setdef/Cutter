# frozen_string_literal: true

require "test_helper"
require "support/rubygems_connect_test_case"

class ConnectRubyGemsLimitTest < RubyGemsConnectTestCase
  def setup
    super
    site.release("invoice-0.1.0.gem" => "gem bytes", "invoice-0.1.0-x86_64-linux.gem" => "linux bytes",
                 "receipt-0.1.0.gem" => "receipt bytes")
    site.says("GET /api/v1/versions/receipt.json", 404, "Not found.")
    site.says(ConnectedSite::PUSH, 429, "Retry later")
  end

  def test_pushes_nothing_after_the_limit_is_reached
    connect

    assert_equal ["linux bytes"], site.bodies(ConnectedSite::PUSH)
  end

  def test_says_that_the_limit_holds_the_files_back
    run = connect

    assert_equal [1, "RubyGems.org's limit on pushes is reached, so Cutter didn't push " \
                     "invoice-0.1.0-x86_64-linux.gem and invoice-0.1.0.gem, which can go up later"],
                 [run.status, run.said]
  end
end
