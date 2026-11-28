# frozen_string_literal: true

require "ipaddr"
require "socket"

module NetworkGuard
  class Refused < StandardError
    def initialize(host, port)
      super("A test tried to reach the network at #{host} port #{port}. " \
            "Tests may connect only to loopback addresses.")
    end
  end

  def self.check(host, port)
    raise Refused.new(host, port) unless loopback?(host)
  end

  def self.check_sockaddr(sockaddr)
    address = sockaddr.is_a?(Addrinfo) ? sockaddr : Addrinfo.new(sockaddr)
    check(address.ip_address, address.ip_port) if address.ip?
  end

  # A host name other than localhost is refused without resolving it, because
  # resolving it would itself reach the network.
  def self.loopback?(host)
    host == "localhost" || IPAddr.new(host).loopback?
  rescue IPAddr::InvalidAddressError
    false
  end

  module GuardedTCPSocket
    def initialize(host, port, ...)
      NetworkGuard.check(host, port)
      super
    end
  end

  module GuardedSocket
    def connect(sockaddr)
      NetworkGuard.check_sockaddr(sockaddr)
      super
    end

    def connect_nonblock(sockaddr, ...)
      NetworkGuard.check_sockaddr(sockaddr)
      super
    end
  end

  module GuardedUDPSocket
    def connect(host, port)
      NetworkGuard.check(host, port)
      super
    end

    def send(message, flags, *destination)
      NetworkGuard.check(*destination) if destination.size == 2
      super
    end
  end

  TCPSocket.prepend(GuardedTCPSocket)
  Socket.prepend(GuardedSocket)
  UDPSocket.prepend(GuardedUDPSocket)
end
