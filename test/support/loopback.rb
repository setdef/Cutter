# frozen_string_literal: true

require "socket"
require "tmpdir"

module Loopback
  def self.tcp_server(&)
    TCPServer.open("127.0.0.1", 0) { |server| yield server.addr[1] }
  end

  def self.udp_receiver
    UDPSocket.open do |receiver|
      receiver.bind("127.0.0.1", 0)
      yield receiver, receiver.addr[1]
    end
  end

  def self.udp_pair
    udp_receiver do |receiver, port|
      sender = UDPSocket.new
      begin
        sender.connect("127.0.0.1", port)
        yield sender, receiver
      ensure
        sender.close
      end
    end
  end

  def self.unix_server
    Dir.mktmpdir do |dir|
      path = File.join(dir, "loopback.sock")
      UNIXServer.open(path) { yield path }
    end
  end
end
