# frozen_string_literal: true

require "test_helper"
require "support/loopback"

class NetworkGuardTCPLoopbackTest < Minitest::Test
  def test_creates_a_tcp_socket_to_a_loopback_address
    assert_connects { |port| TCPSocket.new("127.0.0.1", port) }
  end

  def test_opens_a_tcp_socket_to_a_loopback_address
    assert_connects { |port| TCPSocket.open("127.0.0.1", port) }
  end

  def test_creates_a_tcp_socket_to_localhost
    assert_connects { |port| TCPSocket.new("localhost", port) }
  end

  def test_creates_a_tcp_socket_with_no_host_which_means_localhost
    assert_connects { |port| TCPSocket.new(nil, port) }
  end

  def test_connects_a_socket_to_a_loopback_address
    assert_connects { |port| Socket.tcp("127.0.0.1", port) }
  end

  def test_connects_without_blocking_to_a_loopback_address
    Loopback.tcp_server do |port|
      socket = Socket.new(:INET, :STREAM)
      result = socket.connect_nonblock(Socket.sockaddr_in(port, "127.0.0.1"), exception: false)

      assert_includes [0, :wait_writable], result
    ensure
      socket&.close
    end
  end

  private

  def assert_connects
    Loopback.tcp_server do |port|
      socket = yield port

      assert_equal port, socket.remote_address.ip_port
    ensure
      socket&.close
    end
  end
end
