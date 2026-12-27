# frozen_string_literal: true

require "rubygems"
require "rubygems/vendored_net_http"
require "rubygems/gemcutter_utilities/webauthn_listener"
require "socket"

module Cutter
  module CommandLine
    module BrowserAnswer
      def self.open(origin)
        server = TCPServer.new("127.0.0.1", 0)
        listener = Gem::GemcutterUtilities::WebauthnListener.listener_thread(origin, server)
        begin
          yield server.addr[1]
        ensure
          listener.kill
          listener.join
        end
      end
    end
  end
end
