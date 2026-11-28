# frozen_string_literal: true

require "test_helper"
require "tmpdir"

class NetworkGuardTest < Minitest::Test
  # 192.0.2.1 is in TEST-NET-1 (RFC 5737), which is never routed, so a broken
  # guard fails these tests with a timeout instead of reaching a real host.
  UNROUTED = "192.0.2.1"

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
    socket = UDPSocket.new

    assert_raises(NetworkGuard::Refused) { socket.connect(UNROUTED, 53) }
  ensure
    socket&.close
  end

  def test_refuses_a_udp_datagram_to_a_remote_address
    socket = UDPSocket.new

    assert_raises(NetworkGuard::Refused) { socket.send("query", 0, UNROUTED, 53) }
  ensure
    socket&.close
  end

  def test_connects_to_a_loopback_address
    with_local_server do |port|
      sockets = [TCPSocket.new("127.0.0.1", port), TCPSocket.new("localhost", port), Socket.tcp("127.0.0.1", port)]

      assert_equal [port] * 3, sockets.map { |socket| socket.remote_address.ip_port }
    ensure
      sockets&.each(&:close)
    end
  end

  def test_connects_without_blocking_to_a_loopback_address
    with_local_server do |port|
      socket = Socket.new(:INET, :STREAM)

      assert_includes [0, :wait_writable], socket.connect_nonblock(Socket.sockaddr_in(port, "127.0.0.1"), exception: false)
    ensure
      socket&.close
    end
  end

  def test_connects_to_a_unix_socket
    Dir.mktmpdir do |dir|
      path = File.join(dir, "guard.sock")
      server = UNIXServer.new(path)
      socket = Socket.unix(path)

      assert_equal path, socket.remote_address.unix_path
    ensure
      socket&.close
      server&.close
    end
  end

  def test_sends_udp_datagrams_to_a_loopback_address
    receiver = UDPSocket.new
    receiver.bind("127.0.0.1", 0)
    port = receiver.addr[1]
    connected = UDPSocket.new
    connected.connect("127.0.0.1", port)
    connected.send("ping", 0)
    unconnected = UDPSocket.new
    unconnected.send("pong", 0, "127.0.0.1", port)

    assert_equal %w[ping pong], [receiver.recv(4), receiver.recv(4)]
  ensure
    [connected, unconnected, receiver].compact.each(&:close)
  end

  private

  def with_local_server
    server = TCPServer.new("127.0.0.1", 0)
    yield server.addr[1]
  ensure
    server&.close
  end
end
