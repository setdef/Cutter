# frozen_string_literal: true

require "test_helper"
require "support/rubygems_connect_test_case"

class ConnectRubyGemsSlowTest < RubyGemsConnectTestCase
  def test_has_every_gem_before_the_ten_minutes_of_the_key_begin
    site.release("invoice-0.1.0.gem" => "gem bytes", "invoice-0.1.0-x86_64-linux.gem" => "linux bytes")
    connect

    downloads = places("GET /assets/")

    assert_equal 2, downloads.size
    assert_operator downloads.max, :<, places(ConnectedSite::KEY).min
  end

  private

  def places(start)
    lines = site.requests.map(&:line)
    lines.each_index.select { lines[it].start_with?(start) }
  end
end
