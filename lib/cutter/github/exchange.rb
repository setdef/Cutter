# frozen_string_literal: true

require "English"
require "net/http"
require "openssl"
require "timeout"
require "zlib"
require_relative "error"
require_relative "response"

module Cutter
  module GitHub
    class Exchange
      def initialize(request, timeouts, log, shown: nil)
        @request = request
        @timeouts = timeouts
        @log = log
        @shown = shown
      end

      def response = Response.new(target, answer)

      def answer
        @log.puts "Cutter: #{line}"
        start { |http| http.request(@request) }
      rescue Timeout::Error, SystemCallError, SocketError, IOError, OpenSSL::SSL::SSLError, Zlib::Error,
             Net::ProtocolError, Net::HTTPBadResponse, Net::HTTPHeaderSyntaxError, ArgumentError
        # Net::HTTP documents no list of what it raises when the network drops a
        # request or it can't read the answer, and gives these no class in
        # common below StandardError, which would take in a defect of Cutter's
        # too. ArgumentError is for a carriage return in a header's value.
        #
        # The message of a line Net::HTTP can't read quotes the line, and an
        # error shows its cause when something prints it whole.
        raise Unanswered, "#{target} failed with #{$ERROR_INFO.class}", cause: nil
      end

      def target = @shown || "#{@request.method} #{@request.path}"

      private

      def line = @shown || "#{@request.method} #{@request.uri}"

      def start(&)
        uri = @request.uri
        # By default, Net::HTTP returns a body that ends before its length as a
        # whole one.
        Net::HTTP.start(uri.hostname.to_s, uri.port, use_ssl: secure?, ignore_eof: false, **@timeouts, &)
      end

      def secure? = @request.uri.scheme == "https"
    end
  end
end
