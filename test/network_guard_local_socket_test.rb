# frozen_string_literal: true

require "test_helper"
require "support/loopback"

class NetworkGuardLocalSocketTest < Minitest::Test
  DATAGRAM = "ping"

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
