# frozen_string_literal: true

require "ipaddr"
require "socket"

module NetworkGuard
  class Refused < StandardError
    def initialize(host, port = nil)
      super("A test tried to reach the network at #{port ? "#{host} port #{port}" : host}. " \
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

  def self.check_destination(*destination)
    # A datagram's destination is a host and a port, or a packed socket address,
    # or absent when the socket is connected or the message goes to a stream.
    destination.size == 2 ? check(*destination) : destination.compact.each { |sockaddr| check_sockaddr(sockaddr) }
  end

  # A nil host means localhost. A host name other than localhost is refused
  # without resolving it, because resolving it would itself reach the network.
  LOCALHOST = ["localhost", nil].freeze

  def self.loopback?(host)
    LOCALHOST.include?(host) || IPAddr.new(host).loopback?
  rescue IPAddr::InvalidAddressError
    false
  end

  def self.check_client(socket_class, host, port)
    # TCPServer inherits these class methods, and takes a host to listen on
    # rather than one to connect to, so only a client socket is checked.
    check(host, port) unless socket_class <= TCPServer
  end

  module GuardedTCPSocketClass
    # Net::HTTP calls TCPSocket.open, which creates the socket in C without
    # calling new, so both class methods need the check.
    %i[new open].each do |method_name|
      define_method(method_name) do |*arguments, **options, &block|
        NetworkGuard.check_client(self, *arguments.first(2))
        super(*arguments, **options, &block)
      end
    end
  end

  module GuardedSocketClass
    def tcp(host, port, ...)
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
  end

  module GuardedSend
    def send(message, flags, *destination)
      NetworkGuard.check_destination(*destination)
      super
    end
  end

  module GuardedBasicSocket
    include GuardedSend

    def sendmsg(*arguments)
      NetworkGuard.check_destination(arguments[2])
      super
    end

    def sendmsg_nonblock(*arguments, **)
      NetworkGuard.check_destination(arguments[2])
      super
    end
  end

  TCPSocket.singleton_class.prepend(GuardedTCPSocketClass)
  Socket.singleton_class.prepend(GuardedSocketClass)
  Socket.prepend(GuardedSocket)
  # UDPSocket defines its own send, apart from the BasicSocket#send that
  # Socket uses, so both classes get GuardedSend.
  UDPSocket.prepend(GuardedUDPSocket, GuardedSend)
  BasicSocket.prepend(GuardedBasicSocket)
end

require_relative "network_guard/lookup"
