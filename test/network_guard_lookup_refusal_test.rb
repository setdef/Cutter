# frozen_string_literal: true

require "test_helper"

class NetworkGuardLookupRefusalTest < Minitest::Test
  # example.invalid never resolves (RFC 6761), so a broken guard fails these
  # tests with a lookup error instead of reaching a real name server.
  REMOTE_NAME = "example.invalid"
  DEPRECATED_LOOKUP = :gethostbyname

  def test_refuses_to_resolve_a_remote_name_with_socket_getaddrinfo
    error = assert_raises(NetworkGuard::Refused) { Socket.getaddrinfo(REMOTE_NAME, 80) }

    assert_equal "A test tried to reach the network at example.invalid port 80. " \
                 "Tests may connect only to loopback addresses.", error.message
  end

  def test_refuses_to_resolve_a_remote_name_with_addrinfo_getaddrinfo
    assert_raises(NetworkGuard::Refused) { Addrinfo.getaddrinfo(REMOTE_NAME, 80) }
  end

  def test_refuses_to_resolve_a_remote_name_with_addrinfo_tcp
    assert_raises(NetworkGuard::Refused) { Addrinfo.tcp(REMOTE_NAME, 80) }
  end

  def test_refuses_to_resolve_a_remote_name_with_addrinfo_udp
    assert_raises(NetworkGuard::Refused) { Addrinfo.udp(REMOTE_NAME, 80) }
  end

  def test_refuses_to_resolve_a_remote_name_with_addrinfo_ip
    assert_raises(NetworkGuard::Refused) { Addrinfo.ip(REMOTE_NAME) }
  end

  def test_refuses_to_resolve_a_remote_name_with_ipsocket_getaddress
    assert_raises(NetworkGuard::Refused) { IPSocket.getaddress(REMOTE_NAME) }
  end

  def test_refuses_to_resolve_a_remote_name_with_tcpsocket_gethostbyname
    error = assert_raises(NetworkGuard::Refused) { TCPSocket.public_send(DEPRECATED_LOOKUP, REMOTE_NAME) }

    assert_equal "A test tried to reach the network at example.invalid. " \
                 "Tests may connect only to loopback addresses.", error.message
  end

  def test_refuses_to_resolve_a_remote_name_with_socket_gethostbyname
    assert_raises(NetworkGuard::Refused) { Socket.public_send(DEPRECATED_LOOKUP, REMOTE_NAME) }
  end
end
