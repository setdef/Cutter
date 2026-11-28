# frozen_string_literal: true

require "English"
require "net/http"
require "timeout"
require_relative "error"
require_relative "response"

module Cutter
  module GitHub
    class Exchange
      def initialize(request, timeouts, log)
        @request = request
        @timeouts = timeouts
        @log = log
      end

      def response
        @log.puts "Cutter: #{line}"
        Response.new(target, start { |http| http.request(@request) })
      rescue Timeout::Error, SystemCallError, SocketError
        raise Unanswered, "#{target} failed with #{$ERROR_INFO.class}"
      end

      private

      def line = "#{@request.method} #{@request.uri}"

      def target = "#{@request.method} #{@request.path}"

      def start(&)
        uri = @request.uri
        Net::HTTP.start(uri.hostname.to_s, uri.port, use_ssl: secure?, **@timeouts, &)
      end

      def secure? = @request.uri.scheme == "https"
    end
  end
end
