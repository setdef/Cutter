# frozen_string_literal: true

require "test_helper"
require "support/loopback"

class NetworkGuardUDPLoopbackTest < Minitest::Test
  DATAGRAM = "ping"

  def test_sends_on_a_udp_socket_connected_to_a_loopback_address
    Loopback.udp_pair do |sender, receiver|
      sender.send(DATAGRAM, 0)

      assert_equal DATAGRAM, receiver.recv(DATAGRAM.bytesize)
    end
  end

  def test_sends_a_udp_datagram_to_a_loopback_address
    assert_delivers { |sender, port| sender.send(DATAGRAM, 0, "127.0.0.1", port) }
  end

  def test_sends_a_udp_datagram_to_a_loopback_socket_address
    assert_delivers { |sender, port| sender.send(DATAGRAM, 0, Socket.sockaddr_in(port, "127.0.0.1")) }
  end

  def test_sends_a_message_with_sendmsg_to_a_loopback_socket_address
    assert_delivers { |sender, port| sender.sendmsg(DATAGRAM, 0, Socket.sockaddr_in(port, "127.0.0.1")) }
  end

  def test_sends_a_message_with_sendmsg_on_a_connected_socket
    Loopback.udp_pair do |sender, receiver|
      sender.sendmsg(DATAGRAM)

      assert_equal DATAGRAM, receiver.recv(DATAGRAM.bytesize)
    end
  end

  def test_sends_a_message_with_sendmsg_nonblock_to_a_loopback_socket_address
    assert_delivers do |sender, port|
      sender.sendmsg_nonblock(DATAGRAM, 0, Socket.sockaddr_in(port, "127.0.0.1"))
    end
  end

  private

  def assert_delivers
    Loopback.udp_receiver do |receiver, port|
      sender = UDPSocket.new
      yield sender, port

      assert_equal DATAGRAM, receiver.recv(DATAGRAM.bytesize)
    ensure
      sender&.close
    end
  end
end
