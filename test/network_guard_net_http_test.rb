# frozen_string_literal: true

require "test_helper"
require "net/http"

class NetworkGuardNetHTTPTest < Minitest::Test
  def test_refuses_a_net_http_request_to_a_remote_host
    http = Net::HTTP.new("192.0.2.1", 80)
    http.open_timeout = 1

    error = assert_raises(NetworkGuard::Refused) { http.get("/") }

    assert_match "192.0.2.1 port 80", error.message
  end

  def test_refuses_a_socket_tcp_to_a_host_name_without_resolving_it
    assert_raises(NetworkGuard::Refused) { Socket.tcp("example.invalid", 443, connect_timeout: 1) }
  end
end
