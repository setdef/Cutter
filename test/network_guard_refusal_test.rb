# frozen_string_literal: true

require "test_helper"

class NetworkGuardRefusalTest < Minitest::Test
  # 192.0.2.1 is in TEST-NET-1 (RFC 5737), which is never routed, so a broken
  # guard fails these tests with a timeout instead of reaching a real host.
  UNROUTED = "192.0.2.1"
  DATAGRAM = "query"
  REMOTE_SOCKADDR = Socket.sockaddr_in(53, UNROUTED)

  def test_refuses_a_tcp_socket_to_a_remote_address
    error = assert_raises(NetworkGuard::Refused) do
      TCPSocket.new(UNROUTED, 443, connect_timeout: 1)
    end

    assert_equal "A test tried to reach the network at 192.0.2.1 port 443. " \
                 "Tests may connect only to loopback addresses.", error.message
  end

  def test_refuses_a_tcp_socket_to_a_host_name_without_resolving_it
    assert_raises(NetworkGuard::Refused) { TCPSocket.new("example.com", 443, connect_timeout: 1) }
  end

  def test_refuses_a_socket_connect_to_a_remote_address
    assert_raises(NetworkGuard::Refused) { Socket.tcp(UNROUTED, 443, connect_timeout: 1) }
  end

  def test_refuses_a_blocking_socket_connect_to_a_remote_address
    socket = Socket.new(:INET, :STREAM)

    assert_raises(NetworkGuard::Refused) { socket.connect(Socket.sockaddr_in(443, UNROUTED)) }
  ensure
    socket&.close
  end

  def test_refuses_a_nonblocking_socket_connect_to_a_remote_address
    socket = Socket.new(:INET, :STREAM)

    assert_raises(NetworkGuard::Refused) do
      socket.connect_nonblock(Socket.sockaddr_in(443, UNROUTED), exception: false)
    end
  ensure
    socket&.close
  end

  def test_refuses_a_udp_socket_connect_to_a_remote_address
    assert_udp_refused { |socket| socket.connect(UNROUTED, 53) }
  end

  def test_refuses_a_udp_datagram_to_a_remote_address
    assert_udp_refused { |socket| socket.send(DATAGRAM, 0, UNROUTED, 53) }
  end

  def test_refuses_a_udp_datagram_sent_to_a_remote_socket_address
    assert_udp_refused { |socket| socket.send(DATAGRAM, 0, REMOTE_SOCKADDR) }
  end

  def test_refuses_a_message_sent_with_sendmsg_to_a_remote_socket_address
    assert_udp_refused { |socket| socket.sendmsg(DATAGRAM, 0, REMOTE_SOCKADDR) }
  end

  def test_refuses_a_message_sent_with_sendmsg_nonblock_to_a_remote_socket_address
    assert_udp_refused { |socket| socket.sendmsg_nonblock(DATAGRAM, 0, REMOTE_SOCKADDR, exception: false) }
  end

  private

  def assert_udp_refused(&)
    socket = UDPSocket.new

    assert_raises(NetworkGuard::Refused) { yield socket }
  ensure
    socket&.close
  end
end
