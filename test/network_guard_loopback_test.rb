# frozen_string_literal: true

require "test_helper"
require "support/loopback"

class NetworkGuardLoopbackTest < Minitest::Test
  DATAGRAM = "ping"

  def test_connects_to_a_loopback_address
    Loopback.tcp_server do |port|
      sockets = [TCPSocket.new("127.0.0.1", port), TCPSocket.new("localhost", port), Socket.tcp("127.0.0.1", port)]

      assert_equal([port] * 3, sockets.map { |socket| socket.remote_address.ip_port })
    ensure
      sockets&.each(&:close)
    end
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

  def test_connects_to_a_unix_socket
    Loopback.unix_server do |path|
      socket = Socket.unix(path)

      assert_equal path, socket.remote_address.unix_path
    ensure
      socket&.close
    end
  end

  def test_sends_on_a_udp_socket_connected_to_a_loopback_address
    Loopback.udp_pair do |sender, receiver|
      sender.send(DATAGRAM, 0)

      assert_equal DATAGRAM, receiver.recv(DATAGRAM.bytesize)
    end
  end

  def test_sends_a_udp_datagram_to_a_loopback_address
    Loopback.udp_receiver do |receiver, port|
      sender = UDPSocket.new
      sender.send(DATAGRAM, 0, "127.0.0.1", port)

      assert_equal DATAGRAM, receiver.recv(DATAGRAM.bytesize)
    ensure
      sender&.close
    end
  end
end
