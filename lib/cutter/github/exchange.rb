# frozen_string_literal: true

require "English"
require "net/http"
require "timeout"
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
      rescue Timeout::Error, SystemCallError, SocketError
        raise Unanswered, "#{target} failed with #{$ERROR_INFO.class}"
      end

      def target = @shown || "#{@request.method} #{@request.path}"

      private

      def line = @shown || "#{@request.method} #{@request.uri}"

      def start(&)
        uri = @request.uri
        Net::HTTP.start(uri.hostname.to_s, uri.port, use_ssl: secure?, **@timeouts, &)
      end

      def secure? = @request.uri.scheme == "https"
    end
  end
end
