# frozen_string_literal: true

require "ipaddr"
require "socket"

module NetworkGuard
  def self.check_lookup(host, port = nil)
    # Resolving a name reaches a name server, so a name other than localhost is
    # refused before it is resolved. An IP address needs no lookup, and the
    # guards of connecting and sending judge where it points.
    raise Refused.new(host, port) unless LOCALHOST.include?(host) || ip_address?(host)
  end

  def self.ip_address?(host)
    IPAddr.new(host)
    true
  rescue IPAddr::InvalidAddressError
    false
  end

  module GuardedGetaddrinfo
    def getaddrinfo(host, service = nil, ...)
      NetworkGuard.check_lookup(host, service)
      super
    end
  end

  module GuardedAddrinfoClass
    def tcp(host, port, ...)
      NetworkGuard.check_lookup(host, port)
      super
    end

    def udp(host, port, ...)
      NetworkGuard.check_lookup(host, port)
      super
    end

    def ip(host)
      NetworkGuard.check_lookup(host)
      super
    end
  end

  module GuardedGethostbyname
    def gethostbyname(host)
      NetworkGuard.check_lookup(host)
      super
    end
  end

  module GuardedIPSocketClass
    def getaddress(host)
      NetworkGuard.check_lookup(host)
      super
    end
  end

  # Socket.getaddrinfo and Addrinfo.getaddrinfo are separate methods in C,
  # and so are the others, so each is guarded where it is defined.
  Socket.singleton_class.prepend(GuardedGetaddrinfo, GuardedGethostbyname)
  Addrinfo.singleton_class.prepend(GuardedGetaddrinfo, GuardedAddrinfoClass)
  TCPSocket.singleton_class.prepend(GuardedGethostbyname)
  IPSocket.singleton_class.prepend(GuardedIPSocketClass)
end
