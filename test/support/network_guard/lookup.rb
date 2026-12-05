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

  # The classes that have the deprecated lookup, chosen before the guard is
  # prepended. Ruby 4.1 removed it, and a guard for a method a Ruby lacks would
  # make that Ruby's classes seem to have it.
  DEPRECATED_LOOKUP_CLASSES = [Socket, TCPSocket].select do |lookup_class|
    lookup_class.respond_to?(:gethostbyname)
  end.freeze

  # Socket.getaddrinfo and Addrinfo.getaddrinfo are separate methods in C,
  # and so are the others, so each is guarded where it is defined.
  Socket.singleton_class.prepend(GuardedGetaddrinfo)
  Addrinfo.singleton_class.prepend(GuardedGetaddrinfo, GuardedAddrinfoClass)
  DEPRECATED_LOOKUP_CLASSES.each { |lookup_class| lookup_class.singleton_class.prepend(GuardedGethostbyname) }
  IPSocket.singleton_class.prepend(GuardedIPSocketClass)
end
