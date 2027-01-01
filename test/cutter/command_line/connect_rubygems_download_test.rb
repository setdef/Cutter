# frozen_string_literal: true

require "test_helper"
require "support/rubygems_connect_test_case"

class ConnectRubyGemsDownloadTest < RubyGemsConnectTestCase
  def setup
    super
    site.release("invoice-0.1.0.gem" => "gem bytes", "invoice-0.1.0-x86_64-linux.gem" => "linux bytes")
    site.says("GET /assets/invoice-0.1.0-x86_64-linux.gem", 404, "Not Found")
  end

  def test_says_which_download_failed_and_pushes_the_rest
    run = connect

    assert_includes run.said, "cutter couldn't download invoice-0.1.0-x86_64-linux.gem: "
    assert_empty site.bodies(ConnectedSite::PUSH) - ["gem bytes"]
    assert_equal 1, run.status
  end

  def test_asks_for_no_password_and_downloads_nothing_without_a_terminal
    assert_stopped "it asks for your RubyGems.org password, and standard input is no terminal; run it in one",
                   connect(input: StringIO.new)
    assert_empty(site.requests.map(&:line).grep(%r{/assets/}))
  end
end
