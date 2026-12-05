# frozen_string_literal: true

require "test_helper"

class NetworkGuardLookupTest < Minitest::Test
  DEPRECATED_LOOKUP = :gethostbyname

  class OwnLookup
    def self.gethostbyname(host) = [host]

    # Guarded as the real classes are, so that the guard runs on a Ruby that
    # has removed the real lookup.
    singleton_class.prepend(NetworkGuard::GuardedGethostbyname)
  end

  def test_resolves_localhost
    assert_resolves "localhost"
  end

  def test_resolves_a_loopback_address
    assert_resolves "127.0.0.1"
  end

  def test_resolves_a_loopback_address_of_the_second_family
    assert_resolves "::1"
  end

  def test_resolves_no_name
    assert_resolves nil
  end

  def test_resolves_localhost_with_the_single_name_lookups
    assert_predicate Addrinfo.ip("localhost"), :ip?
    assert_equal "127.0.0.1", IPSocket.getaddress("127.0.0.1")
  end

  def test_resolves_localhost_with_the_deprecated_lookups
    # The deprecated lookups are called by name, because calling them is the
    # point, and they warn, which the test helper makes an error.
    without_warnings do
      NetworkGuard::DEPRECATED_LOOKUP_CLASSES.each do |lookup|
        refute_empty lookup.public_send(DEPRECATED_LOOKUP, "localhost")
      end
    end
  end

  def test_guards_a_deprecated_lookup_of_its_own
    assert_equal ["localhost"], OwnLookup.public_send(DEPRECATED_LOOKUP, "localhost")
    assert_raises(NetworkGuard::Refused) { OwnLookup.public_send(DEPRECATED_LOOKUP, "example.invalid") }
  end

  def test_leaves_an_address_that_needs_no_lookup_to_the_connection_guards
    assert_equal "192.0.2.1", Addrinfo.getaddrinfo("192.0.2.1", 80).first.ip_address
  end

  private

  def assert_resolves(host)
    refute_empty Socket.getaddrinfo(host, 80)
    refute_empty Addrinfo.getaddrinfo(host, 80)
    assert_predicate Addrinfo.tcp(host, 80), :ip?
    assert_predicate Addrinfo.udp(host, 80), :ip?
  end

  def without_warnings
    verbose = $VERBOSE
    $VERBOSE = nil
    yield
  ensure
    $VERBOSE = verbose
  end
end
